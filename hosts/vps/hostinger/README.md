# Hostinger VPS (`msdqn`)

Production box at `72.62.125.38`. Runs the non-KYA sites behind Caddy (KYA apps moved to DigitalOcean on 2026-09-28).
Per-app detail lives in [`services/README.md`](services/README.md).

## Layout

| File | Purpose |
|---|---|
| `default.nix` | Host entry point — imports, Caddy, networking, swap |
| `hardware.nix` | Hardware/boot configuration |
| `disk-config.nix` | disko layout |
| `services/` | One module per app |

## Networking

Static IPv4 on `ens18`, /24, explicit default gateway. DNS is `8.8.8.8` and
`1.1.1.1`. Only 80 and 443 are opened here; 22 comes from `profiles/server.nix`.

A 2 GB `/swapfile` is configured on top of the zram swap from the server profile.

## Tailscale

`services.tailscale` runs `tailscaled` with `openFirewall = true` (41641/udp),
and `tailscale0` is a trusted firewall interface, so tailnet peers reach every
port on the box. No subnet routes or exit node are advertised.

`extraSetFlags = [ "--ssh" ]` turns on Tailscale SSH: the `tailscaled-set` unit
runs `tailscale set --ssh` at each start, so the setting no longer depends on a
manual `tailscale up --ssh`. Log in once after the first deploy:

```sh
sudo tailscale up
```

## Caddy

Caddy is the sole reverse proxy (it replaced nginx on 2026-12-04). It comes
from `profiles/caddy.nix`. The host sets `services.caddy.email = acmeEmail`, and
each app module adds its own entry under `services.caddy.virtualHosts`.

Caddy gets and renews TLS certificates itself and redirects HTTP to HTTPS, so
the host has no `security.acme` certs and no `enableACME`. It keeps its
certificates in `/var/lib/caddy`. 443/udp is open for HTTP/3.

This host does not import `profiles/nginx.nix`, so the nginx fail2ban jails are
not active here. `profiles/caddy.nix` adds three jails on the Caddy access logs
instead (`caddy-auth`, `caddy-bad-request`, `caddy-scan`); see
`profiles/README.md`.

## Deploying

Built **on the VPS** — a Mac cannot cross-compile to `x86_64-linux`:

```sh
clan machines update hostinger \
  --build-host root@72.62.125.38 \
  --target-host root@72.62.125.38
```

A switch reloads Caddy; services whose units did not change keep running.

## Removed subsystems

**SIEM/SOAR (removed).** fluent-bit, the wazuh agent, suricata and the aysiem
heartbeat all ran here and shipped to `ingest-aysiem.msdqn.dev`. All are gone,
along with the `extraHosts` entry that resolved that name.

**auditd (removed).** `profiles/server.nix` carried
`-a exit,always -F arch=b64 -S execve`, logging *every* process execution on the
box at five records per exec. NixOS emits an `auditd.conf` with no
`max_log_file`, `num_logs` or `max_log_file_action`, so `/var/log/audit/audit.log`
grew unbounded — it reached **68 GB**, about two thirds of the disk. Its only
consumers were fluent-bit and wazuh, so it went with them.

If you ever reinstate audit logging, set the rotation keys first.

Note that `auditd` sets `RefuseManualStop`, so a switch cannot stop it. Deleting
its log while it is running frees nothing — the daemon holds the inode open, and
`df` will not move until the process is killed directly. Check `/proc/*/fd` for
`(deleted)` handles before believing space was reclaimed.

**rkm-backend (removed).** A Rust app, kept out of the clan VPS build so no
cargo compile happened on the box. The module, its flake input and its
`rkm_backend_env` sops secret are all deleted. Its
`api.rajawalikaryamulya.co.id` vhost is gone from `default.nix` — restoring the
app means restoring the input, module, secret and vhost together.

**Backups (removed).** See the services README.

## Retained

`fail2ban` stays — it is active blocking, not SIEM/SOAR. It runs the `sshd`
jail and the three Caddy jails; see the Caddy section.
