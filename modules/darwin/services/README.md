# Darwin services

LaunchDaemons managed by nix-darwin.

`postgres.nix` is imported unconditionally; the daemon itself is gated by
`enableAggressiveTweaks` inside the module, because a module argument cannot
drive an `imports` list.

## PostgreSQL

System-wide server on **port 5433**, trust auth. Single-owner machines only.

**Currently off.** Dev databases live in containers under Colima, and this
daemon was failing to start anyway — `org.nixos.postgresql` exited 2 at every
login. Flip the gate to `true` to bring the system-wide server back.

## Tailscale MagicDNS resolver

`tailscale.nix` writes `/etc/resolver/tail17c1ab.ts.net` with
`nameserver 100.100.100.100`. Tailscale itself comes from Homebrew, and that
`tailscaled` registers its DNS server with macOS as a supplemental resolver
with no match domain. macOS then never sends `*.ts.net` queries to it, and
tailnet names fail to resolve, most visibly while ProtonVPN owns the default
route and DNS. The resolver file routes the tailnet domain to MagicDNS
explicitly.

Use the full name, for example `ssh ms@raspi.tail17c1ab.ts.net`. Short names
like `raspi` are not covered. If the tailnet is renamed, change the file name
to the new `MagicDNSSuffix` (`tailscale status --json`).

A second file, `/etc/resolver/tail923739.ts.net`, does the same for machines
shared in from another tailnet. A shared machine keeps its home tailnet's
MagicDNS name, and MagicDNS here still answers for it. `mrscraper34` is the one
in use.

## Tailscale SSH

`tailscale.nix` also adds a `postActivation` step that runs
`tailscale set --ssh` with the Homebrew CLI (`homebrew.prefix`/bin/tailscale)
at each `darwin-rebuild switch`. This turns on Tailscale SSH (`RunSSH`) on
every Mac.

The Herdr iPhone app reaches a Mac through Tailscale SSH, not OpenSSH. Its
sessions start as `/usr/bin/login -f -pq -h <tailnet-ip>` under
`tailscaled be-child ssh-monitor`. A Mac with `RunSSH: false` refuses the
iPhone, even when OpenSSH, keys and `tailscale ping` all work. On 2026-12-05
the Mac mini was the only Mac with it off.

`RunSSH` is a `tailscaled` setting and stays across reboots, so a switch is
enough. If the step prints `daemon not reachable`, start Tailscale and switch
again. Check a Mac with:

```sh
/opt/homebrew/bin/tailscale debug prefs | grep RunSSH
```

The Homebrew CLI is not on `PATH` in a non-interactive SSH shell, so use the
full path.

