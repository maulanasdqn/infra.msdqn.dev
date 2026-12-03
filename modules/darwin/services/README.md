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
