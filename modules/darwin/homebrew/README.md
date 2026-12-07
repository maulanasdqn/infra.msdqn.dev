# Homebrew

nix-darwin's Homebrew integration, for packages that cannot come from nixpkgs.

## `cleanup` is gated

`"zap"` removes unmanaged Homebrew packages **and their data**. That is fine on
the single-owner MacBook and destructive on the shared Mac mini, where it would
wipe the other account's formulae.

The shared machine uses `"none"`, which never touches packages this config does
not declare. The switch follows `enableAggressiveTweaks` — see
`../README.md`.

## Why anything is here at all

**xcodegen** comes from Homebrew rather than nixpkgs. Version 2.45+ requires
Swift 6, but nixpkgs' Swift toolchain is still 5.10.1 (even on master), so
nixpkgs can only build xcodegen 2.44.1. Homebrew ships the current release.

Revisit if nixpkgs' Swift catches up.

## `homebrew.taps` must mirror `nix-homebrew.taps`

`taps = builtins.attrNames config.nix-homebrew.taps` is load-bearing, not
decoration.

nix-darwin generates a Brewfile and, when `onActivation.cleanup` is `"zap"`,
runs `brew bundle cleanup`, which removes anything **not** listed in it —
including taps. Leave `homebrew.taps` empty and the Brewfile has no `# Taps`
section, so every activation tries to untap `homebrew/cask` and
`homebrew/core`, and Homebrew refuses:

```
Error: Refusing to untap homebrew/cask because it contains the following
installed formulae or casks: discord, figma, slack, ...
```

That error is emitted during `Homebrew bundle...`, and it is *not* caused by
`autoMigrate`. Activation continues past it, so it is cosmetic — but it means
bundle cleanup is fighting nix-homebrew on every rebuild.

## The taps are already Nix-pinned

With `mutableTaps = false`, nix-homebrew replaces the tap directories with
read-only copies of the flake inputs, on the `/nix` volume:

```
dr-xr-xr-x root  /opt/homebrew/Library/Taps/homebrew/homebrew-cask
```

Their contents are byte-identical to the `homebrew-cask` / `homebrew-core`
inputs, and writes are refused. So cask definitions **are** version-pinned and
`brew update` cannot move them. Do not conclude from the untap error that taps
are mutable — check `df` on the tap directory instead.

Because of this, `brew untap --force` fails with `Permission denied` rather than
succeeding, which is the store protecting itself.

## cleanup = "zap" means declared and installed must match

On a machine with `enableAggressiveTweaks` (so `cleanup = "zap"`), anything
installed but not declared in `casks`/`brews` is removed **with its data** on
activation. Keep the two in sync; drift is a package waiting to be deleted.

## tailscale is not here any more

Tailscale used to be a `brews` entry running as a root `brew services` daemon.
It now comes from nixpkgs through nix-darwin's `services.tailscale`; see
`../services/README.md`. On `"none"` Macs (the Mac mini) the formula stays
until it is removed by hand, and its CLI in `/opt/homebrew/bin` shadows the
nixpkgs one on `PATH` until then.

`brew uninstall tailscale` fails with `Could not remove tailscale keg!`: the
keg's `bin/` and `tailscaled` became root-owned while the formula ran as a root
`brew services` daemon, and `brew` runs as the user. On `cleanup = "zap"` Macs
the same error stops the switch at `Homebrew bundle...`, before home-manager
and `postActivation` run. Remove the keg with
`sudo rm -rf /opt/homebrew/Cellar/tailscale` and switch again. The new daemon
is already running by then, from `/nix/store`, so nothing uses the keg.

## Left out on `macbook-mrscraper`

Two shared entries cannot be installed from scratch, so the MacBook skips them
with the same `config.networking.hostName` gate that keeps Discord off the Mac
mini. They are spliced in at their original position so the other Macs'
Brewfiles, and their system derivations, stay byte-identical.

- **`swiftlint`** has a build requirement on the full Xcode app. The MacBook
  has only the Command Line Tools, so `brew bundle` fails with "An unsatisfied
  requirement failed this build". Install Xcode there and drop the gate to get
  it back.
- **`chromium`** was disabled in homebrew-cask on 2026-09-01 because it does
  not pass Gatekeeper. A disabled cask can no longer be installed, but a copy
  that is already installed stays, which is why the Mac mini and beast still
  list it without error. Any fresh Mac will fail on it; `helium-browser` is the
  Chromium build that still installs.

Because nix-darwin's activation runs with `set -e` and the Homebrew step comes
before home-manager (`postActivation`), one uninstallable entry stops the whole
switch before dotfiles and sops are applied.
