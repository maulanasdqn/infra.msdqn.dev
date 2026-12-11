# Homebrew

nix-darwin's Homebrew integration, for packages that cannot come from nixpkgs.

## `cleanup` is gated

`"zap"` removes unmanaged Homebrew packages **and their data**. The switch
follows `enableAggressiveTweaks` — see `../README.md` — which is true on every
Mac, so all three run `"zap"`.

`"none"` never touches packages this config does not declare. It exists for a
Mac shared with a second account, where zap would wipe that account's
formulae. The Mac mini ran `"none"` until 2026-12-10.

## Why anything is here at all

**xcodegen** comes from Homebrew rather than nixpkgs. Version 2.45+ requires
Swift 6, but nixpkgs' Swift toolchain is still 5.10.1 (even on master), so
nixpkgs can only build xcodegen 2.44.1. Homebrew ships the current release.

Revisit if nixpkgs' Swift catches up.

The rest of the shared list started as one Mac's hand installs. The MacBook's
were declared in its host module before its first zap switch, the Mac mini's
before its first. Both lists became shared on 2026-12-10, so every Mac installs
all of them.

| Package | Why Homebrew |
|---|---|
| `postgresql@17` | Its data directory is `/opt/homebrew/var/postgresql@17`, and it runs with `brew services`. |
| `php@8.3` | Its `php.ini` and pecl extensions are under `/opt/homebrew/etc/php/8.3`. |
| `gstreamer` | Homebrew's formula bundles the base/good/bad/ugly plugin sets. nixpkgs' `gst_all_1.gstreamer` is the core only. |
| `minio-mc` | The `mc` binary, config in `~/.mc`. nixpkgs removed `minio-client` (abandoned upstream, unfixed security issues). |
| `apktool`, `jadx`, `llama.cpp`, `maven`, `poppler`, `shaderc` | Already Homebrew installs on the Mac mini. Declaring them here keeps those installs through its first zap switch instead of reinstalling from nixpkgs. |
| `python@3.12` | Same, and packages pip-installed into it live under `/opt/homebrew/lib/python3.12`. |
| `kitty` cask | GUI app. Its config in `~/.config/kitty` is not managed here. |
| `mitmproxy` cask | Its zap stanza trashes `~/.mitmproxy`, which holds the generated CA that test devices trust. Left undeclared, a zap switch would delete it. |
| `discord` cask | Used to be gated off the Mac mini; now on every Mac. |

The `font-jetbrains-mono-nerd-font` cask is left out on purpose:
`../fonts` already installs `nerd-fonts.jetbrains-mono` from nixpkgs, so zap
removes the duplicate.

The `gcloud-cli` cask was here briefly on 2026-12-10 and now comes from
nixpkgs as `google-cloud-sdk` (see `../../home/packages/README.md`). Its zap
stanza trashes only `/opt/homebrew/share/google-cloud-sdk`, not
`~/.config/gcloud`, so removing it keeps every login.

The `android-ndk` cask (NDK r30, 3.1 GB on the Mac mini) is left out too.
`../android.nix` already ships NDK 27.2 from nixpkgs on every Mac and points
`ANDROID_NDK_ROOT` at it. The Mac mini's first zap switch removes the cask.

## Linux equivalents on the Legion Go S

`modules/nixos/mac-apps.nix` installs the nixpkgs equivalent of every formula
and cask here that has one, on the Legion Go S and the Vivobook. When adding a
package here, add its nixpkgs counterpart there too, or note in
`hosts/workstation/legion-go-s/README.md` why there is none.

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
`../services/README.md`. On a `"none"` Mac the formula stays until it is
removed by hand, and its CLI in `/opt/homebrew/bin` shadows the nixpkgs one on
`PATH` until then. The Mac mini's was removed before it moved to `"zap"`.

`brew uninstall tailscale` fails with `Could not remove tailscale keg!`: the
keg's `bin/` and `tailscaled` became root-owned while the formula ran as a root
`brew services` daemon, and `brew` runs as the user. On `cleanup = "zap"` Macs
the same error stops the switch at `Homebrew bundle...`, before home-manager
and `postActivation` run. Remove the keg with
`sudo rm -rf /opt/homebrew/Cellar/tailscale` and switch again. The new daemon
is already running by then, from `/nix/store`, so nothing uses the keg.

## Left out on `macbook-mrscraper`

Two shared entries cannot be installed from scratch, so the MacBook skips them
with a `config.networking.hostName` gate. They are spliced in at their original
position in the list. These are the only per-host differences in the shared
Homebrew list.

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
