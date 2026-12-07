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

## Tailscale

`tailscale.nix` turns on nix-darwin's `services.tailscale`: `tailscaled` from
nixpkgs, run by launchd as `com.tailscale.tailscaled`. Its version follows the
`nixpkgs` lock, the same as on the NixOS hosts, so a `nixpkgs` bump and a
switch update it.

The daemon runs with no arguments, as the Homebrew formula's did, so it keeps
the state in `/Library/Tailscale`. The Mac keeps its node identity across the
move: name, tailnet IP and `RunSSH`.

### Moving off Homebrew

Until 2026-12-07 Tailscale was the Homebrew formula, run by `brew services` as
`sh.brew.tailscale`. A `preActivation` step boots that daemon out and deletes
its plist before nix-darwin loads its own, so the two never run at once. Where
the plist is absent the step does nothing. The formula itself is covered in
`../homebrew/README.md`.

Do the first switch on a remote Mac over the LAN, not the tailnet. Stopping
the old daemon drops every session that goes through Tailscale, Tailscale SSH
included.

### MagicDNS resolver

The module writes `/etc/resolver/ts.net` with `nameserver 100.100.100.100`.
That covers every `*.ts.net` name: this tailnet (`tail17c1ab.ts.net`) and
machines shared in from other tailnets, which keep their home tailnet's name
(`mrscraper34.tail923739.ts.net`). Without it, `tailscaled` on macOS registers
MagicDNS as a supplemental resolver with no match domain, macOS never sends
`*.ts.net` queries to it, and tailnet names fail to resolve, most visibly
while ProtonVPN owns the default route and DNS. It replaces the per-tailnet
files this module used to write.

Use the full name, for example `ssh ms@raspi.tail17c1ab.ts.net`. Short names
like `raspi` are not covered; the SSH aliases in `modules/home/ssh` are.

## Tailscale SSH

`tailscale.nix` also adds a `postActivation` step that waits up to 10 s for
`/var/run/tailscaled.socket` and runs `tailscale set --ssh` at each
`darwin-rebuild switch`. This turns on Tailscale SSH (`RunSSH`) on every Mac.
The wait matters on a switch that has just started the daemon.

The Herdr iPhone app reaches a Mac through Tailscale SSH, not OpenSSH. Its
sessions start as `/usr/bin/login -f -pq -h <tailnet-ip>` under
`tailscaled be-child ssh-monitor`. A Mac with `RunSSH: false` refuses the
iPhone, even when OpenSSH, keys and `tailscale ping` all work. On 2026-12-05
the Mac mini was the only Mac with it off.

`RunSSH` is a `tailscaled` setting and stays across reboots, so a switch is
enough. If the step prints `daemon not reachable`, start Tailscale and switch
again. Check a Mac with:

```sh
tailscale debug prefs | grep RunSSH
```
