# Profiles

Shared configuration layers. Hosts import a profile rather than repeating
policy.

| File | Scope |
|---|---|
| `base.nix` | Common to every machine — users, SSH keys, nix settings |
| `server.nix` | Headless servers; imports `base.nix` |
| `nginx.nix` | nginx plus its fail2ban jails, for servers that use nginx |
| `caddy.nix` | Caddy plus its fail2ban jails, for servers that use Caddy |
| `desktop.nix` | Every NixOS computer with a screen (`vivobook`, `pc`, `legion-go-s`); imports `base.nix` and the Mac apps |
| `workstation.nix` | NixOS desktops and laptops (`pc`, `vivobook`); imports `desktop.nix` |

## base.nix

Validates the passed config and only creates a non-root user when `username` is
not `"root"` — nix-on-droid and some VPS roles run as root only.

`system.stateVersion = "25.05"` here sets the value for every machine that
does not override it. The Legion (`26.11`) and the vivobook (`27.05`) override
it with `mkForce` because they were installed on later releases. clan's
`state-version` generator is off, so there is no `vars/` file for it; the
"Design notes" in the root `README.md` explain why.

## server.nix

### Build safety

`zramSwap` is enabled (zstd, 50% of RAM) to prevent OOM during builds, and Nix
is deliberately throttled: `max-jobs = 1`, `cores = 2`. A small VPS will
otherwise be killed by its own rebuild.

Substituters include `msdqn.cachix.org` alongside `cache.nixos.org`.

Timezone is forced to UTC. `system.autoUpgrade` is off — deploys are manual from
GitHub.

### Network hardening

Firewall on, **ping responses disabled**, reverse-path drops and refused
connections logged. Only 22/80/443 open.

SSH: no passwords, no keyboard-interactive, no X11 forwarding, no agent
forwarding, `PermitRootLogin = "prohibit-password"`, `MaxAuthTries = 3`,
`LoginGraceTime = 20`. TCP forwarding stays on.

`boot.kernel.sysctl` covers reverse-path filtering, redirect and source-route
rejection, SYN cookies, martian logging, then kernel hardening
(`kptr_restrict`, `dmesg_restrict`, `perf_event_paranoid`, `yama.ptrace_scope`,
`unprivileged_bpf_disabled`, `bpf_jit_harden`) and TCP hardening (`tcp_rfc1337`,
timestamps off).

## nginx.nix

Imported by the DigitalOcean host only. Hostinger uses Caddy instead (see
`hosts/vps/hostinger/README.md`). This file was split out of `server.nix`
without changes; the DigitalOcean derivation hash was identical before and
after the split.

### nginx

Brotli module is loaded for app modules that use it, but **both
`recommendedGzipSettings` and `recommendedBrotliSettings` are force-disabled** —
app modules add their own and would otherwise conflict. Body limit 100 MB,
proxy timeout 300 s, explicit modern cipher suite and curve list.

`appendHttpConfig` defines the rate-limit zones (note: these are nginx config
comments inside a Nix string, so they are not Nix comments and remain in the
file):

| Zone | Rate | For |
|---|---|---|
| `api_limit` | 10 r/s | general API |
| `auth_limit` | 5 r/s | auth endpoints |
| `static_limit` | 50 r/s | static assets |
| `ai_limit` | 2 r/s | LLM calls (expensive) |
| `upload_limit` | 5 r/min | uploads |
| `conn_per_ip` | — | connection cap per IP |

Both limit statuses return 429. `server_tokens`, `client_max_body_size` and
`keepalive_timeout` are already set by `recommendedOptimisation` /
`clientMaxBodySize` and must not be duplicated here.

A default `"_"` vhost returns a plain-text liveness string.

### fail2ban jails

Jails: `nginx-http-auth` (auth failures),
`nginx-botsearch` (bots), `nginx-limit-req` (429s), `nginx-bad-request`
(400s — scanners), `nginx-req-limit` (repeated 403/404 — scanners). The last two
use custom filters written via `environment.etc`.

Because the app domains are grey-cloud, nginx logs real client IPs, so these
jails ban actual users. A single office IP tripping a jail takes out every app
on the box for that network at once.

## caddy.nix

Imported by the Hostinger host only. It enables Caddy and adds three fail2ban
jails that read the per-site JSON access logs
(`/var/log/caddy/access-*.log`). The host sets `services.caddy.email` and each
app module adds its own virtual host.

| Jail | Matches | Ban rule |
|---|---|---|
| `caddy-auth` | `POST /auth/password-login` with status 401 (wrong Hermes password) | 5 in 10 min, 1 h |
| `caddy-bad-request` | status 400 | 20 in 1 min, 30 min |
| `caddy-scan` | status 401, 403 or 404, not on static files | 100 in 1 min, 30 min |

The ban times escalate with the global `bantime-increment` from `server.nix`.

How the filters work:

- All filters share `_caddy_prefix` from `caddy-common.conf`. The prefix
  anchors `<HOST>` to `request.client_ip`, the third field of the request
  object. Values that a client controls (URI, headers) are JSON-escaped, so a
  fake `"client_ip":"..."` or `"status":...` in a header or query string cannot
  match. This was tested with such a request: the ban went to the real source
  IP.
- `datepattern = "ts":{EPOCH}` reads Caddy's Unix timestamp. fail2ban removes
  the matched date text before it applies `failregex`, so the prefix must not
  include `"ts"`. A prefix with `"ts"` matches no line.
- The NixOS default backend is `systemd`, which ignores `logpath`. These jails
  set `backend = auto`.
- The default ban action is `iptables-multiport`, which blocks TCP only. Caddy
  also serves HTTP/3 on 443/udp, so these jails use the all-ports action with
  `protocol = all`. A banned IP loses all ports, SSH included.

Test a filter on the box with full paths. Without a `/`, `fail2ban-regex`
reads the argument as a regex, not a file:

```sh
fail2ban-regex /var/log/caddy/access-hermes.randika.dev.log /etc/fail2ban/filter.d/caddy-scan.conf
```

## server.nix (continued)

### fail2ban

Global `maxretry = 3`, `bantime = 1h`, with escalation up to 168 h
(multipliers `1 2 4 8 16 32 64`). Only the default `sshd` jail lives here; the
nginx jails are in `nginx.nix`.

### Containers

podman with `dockerCompat`, weekly auto-prune, DNS enabled on the default
network. `oci-containers.backend = "podman"`.

`security.lockKernelModules` is **false** — required for containers.
`protectKernelImage` stays on.

### Audit (removed)

`security.auditd` and `security.audit` are explicitly disabled. The old
`-S execve` rule logged every process execution and, with no rotation keys in
the NixOS-generated `auditd.conf`, grew `/var/log/audit/audit.log` to 68 GB. Its
only consumers were fluent-bit and the wazuh agent, both removed. See
`../hosts/vps/hostinger/README.md`.

## desktop.nix

What the workstations and the Legion Go S share, whatever their desktop:

- `base.nix`, and `../modules/nixos/mac-apps.nix`, the Linux equivalents of
  the Macs' Homebrew apps
- NetworkManager and the firewall
- OpenSSH with keys only and no root login, and Tailscale SSH (below)
- Docker 29, started at boot, with the user in the `docker` group
- nix-ld with the C runtime, zlib, OpenSSL and curl, so prebuilt binaries
  that Volta, uv and npm download find `/lib64/ld-linux-x86-64.so.2`
- the three Nerd Fonts the Macs have, Noto (with CJK and emoji), and
  fontconfig defaults of Noto Serif, Noto Sans and JetBrainsMono Nerd Font

### Same apps as the Macs

Every machine that imports this profile gets `mac-apps.nix`. The home config
comes from `../modules/home/shared.nix`: on the workstations through
`../modules/home/nixos.nix`, on the Legion Go S through its `home.nix`. Until
2026-12-11 only the Vivobook imported `mac-apps.nix`, from its host file.

### Before 2026-12-12

The workstation profile and the Legion's `apps.nix` and `default.nix` each
declared these settings, with small differences. Moving them here changed:

- The Legion Go S: Docker starts at boot (it was socket-activated,
  `enableOnBoot = false`), and fontconfig's default serif, sans and monospace
  families are set. Its font list and nix-ld libraries stayed the same set;
  Plasma and nix-ld's defaults already brought them. `programs.steam` puts
  `fonts.packages` into Steam's FHS environment, so Steam was rebuilt
  without a font change.
- The Vivobook: only the order of its system packages. Two of them give the
  same files: `git` (asked for by `base.nix`) and `git-minimal`. With
  collisions ignored, the first one wins, so `/run/current-system/sw/bin/git`
  is now the full `git` instead of `git-minimal`, at the same version
  (2.56.1). Users get git from home-manager, which comes first on `PATH`.
  Both `system-path`s were built and compared: those 404 links were the only
  difference.
- The PC: it lost the Vivobook's touchpad, microphone and fingerprint setup,
  which had been in the workstation profile; it is now in
  `../hosts/workstation/vivobook/peripherals.nix`.

### Tailscale SSH

`services.tailscale` is on, with `openFirewall = true` (41641/udp) and
`extraSetFlags = [ "--ssh" ]`. NixOS runs `tailscale set --ssh` in the
`tailscaled-set` unit at each start, so Tailscale SSH stays on.

The Herdr iPhone app reaches a machine through Tailscale SSH, not OpenSSH. A
machine with Tailscale SSH off refuses it, even when OpenSSH, keys and
`tailscale ping` all work. The macOS side is in
`modules/darwin/services/README.md`.

Tailscale SSH takes port 22 on the tailnet address inside `tailscaled`, so the
host firewall does not apply to it. Access is controlled by the `ssh` rules in
the tailnet policy file. OpenSSH still serves port 22 on the LAN.

A new machine must log in once:

```sh
sudo tailscale up
```

## workstation.nix

`desktop.nix`, plus what a general-purpose PC has and the Legion Go S does
not: `../modules/nixos/android.nix` (the full Android SDK with the emulator),
`../modules/nixos/performance.nix`, PipeWire with the RNNoise source,
printing, the GnuPG agent, Pritunl's daemon, lid and power-key hibernation,
and the Hyprland stack behind `enableTilingWM`.

### Desktop: `enableTilingWM`

Everything Hyprland-specific is gated on `enableTilingWM`: ReGreet on greetd
with its session-path override, the Hyprland session as default, the portal
setup (Hyprland and GTK portals, `hyprland` then `gtk` as the default
backends), hyprlock, swayosd's udev rules, and
the session tools (Nautilus and the GNOME polkit agent, which the Hyprland
config launches, plus swaybg, swayosd, mako and the rest). With it off the
profile brings no desktop and the host chooses one; `vivobook` runs KDE
Plasma.

The portal config in particular must not reach a Plasma host: a
`portals.conf` under `/etc/xdg` is read before Plasma's own
`kde-portals.conf`, so it would route Plasma's file dialogs and screen sharing
to the GTK portal.

Moving Nautilus and the polkit agent into the gated list only reordered
`pc`'s `system-path`. `nix-diff` showed it as the only changed derivation, and
it was identical with list order ignored.
