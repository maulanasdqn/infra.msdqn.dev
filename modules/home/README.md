# home-manager modules

Shared user environment. Several modules follow a deliberate **two-file
pattern**:

- `hm.nix` — the reusable, mobile-safe home-manager module
- `default.nix` — a NixOS/Darwin wrapper that mounts `hm.nix` under the user's
  home-manager and may add desktop-only extras

This exists so nix-on-droid (`honor`) can import `hm.nix` **directly** as a
single-user home-manager config, without dragging in anything desktop-specific.
`zsh/`, `starship/`, `neovim/`, `herdr/`, `tmux/`, `git/`, `ssh/` and
`laravel/` all use it; `docker/hm.nix` holds the shared aliases and
`docker/default.nix` the Mac's Colima.

## shared.nix: one home for every computer

`shared.nix` is a plain home-manager module, imported by every computer and
phone: `darwin.nix` for the three Macs, `nixos.nix` for the NixOS
workstations (`vivobook`, `pc`), `hosts/workstation/legion-go-s/home.nix`,
`hosts/android/phone` for the nix-on-droid phones, `hosts/android/poco-f3` and
`wsl.nix` for NixOS-WSL. It holds the
`hm.nix` of each module above, the package lists in `packages/` (`cli.nix` and
`dev.nix`), Git LFS and the man page switch. So zsh, nvim, tmux, git, ssh,
Herdr and every CLI and dev tool are the same on all of them. GUI apps are
outside it: Homebrew casks on the Macs (`../darwin/homebrew`), their nixpkgs
equivalents on Linux (`../nixos/mac-apps.nix`).

On Linux it also sets `BROWSER` and the `xdg.mimeApps` handlers to Helium and
registers Claude Code's `claude-cli://` handler. `mimeapps.list` is `force`d:
Claude Code registers that handler by rewriting the file, which replaces the
home-manager link. home-manager then backs it up once and refuses to clobber
the backup on the next switch, so `home-manager-<user>.service` fails.
Declaring the handler here means the overwrite loses nothing.

What stays per machine is what one platform or device cannot share: the
Macs' Colima, sops, wallpaper and launchd services; the workstations' battery
notifier and the Hyprland modules; the Legion Go S's Game Mode shortcut and
lsfg-vk; the phones' Nix-on-Droid base and sshd. The servers do not import
`shared.nix`: `nixos-server.nix` and `nixos-raspi.nix` keep their own short
lists. WSL has imported it since 2026-12-12 (`hosts/wsl/README.md`).

The proot phones evaluate it against nixpkgs, home-manager and nixvim 25.11
(see `hosts/android/honor/README.md`), so their versions trail the
computers' and their generated `.zshrc`/`.zshenv` boilerplate differs. The
settings, aliases and package lists are the same. Two modules adapt to the
older release: `ssh/hm.nix` writes `matchBlocks` where home-manager has no
`programs.ssh.settings`, and `herdr/hm.nix` falls back to
`pkgs/herdr-bin` where nixpkgs has no `herdr`.

Before 2026-12-11 the Macs, the workstations and the Legion Go S each listed
their own modules and packages, and had drifted apart. The move kept every
Mac dotfile byte-identical except `.config/git/config` (Git LFS) and removed
no package from any machine, except nixpkgs' Rust toolchain on the Vivobook,
which `rustup` replaced.

| Directory | Notes |
|---|---|
| `neovim/` | Editor + LSP; heaviest use of the split |
| `zsh/`, `starship/` | Wrapper + reusable pair |
| `packages/` | `cli.nix` and `dev.nix`, every computer and phone |
| `tmux/`, `ssh/`, `git/`, `herdr/` | Wrapper + reusable pair |
| `docker/` | Aliases everywhere (`hm.nix`), Colima on macOS (`default.nix`) |
| `laravel/` | PHP 8.3 with Composer and database clients, every computer |
| `hyprland/` | Linux desktop, only where `enableTilingWM` is on |

## macOS apps are copied, not trampolined

`darwin.nix` sets `targets.darwin.copyApps` (and turns off `linkApps`), so
home-manager copies each GUI app into `~/Applications/Home Manager Apps/` as a
real bundle that Spotlight, Raycast and the Dock can find. nix-darwin does the
same for system apps in `/Applications/Nix Apps/`.

This replaced mac-app-util, which built "trampoline" launcher apps with an SBCL
(Common Lisp) binary. On this macOS that binary dies with
`failed to allocate 1048576 bytes at 0x300100000`, which aborted every
`darwin-rebuild switch` partway through activation, left the trampolines stale
and skipped cleanup of removed launch agents.

## Manual disabled

`darwin.nix` skips the home-configuration man page for the same reason as the
nix-darwin manual: its `options.json` comes from nixpkgs' `nixosOptionsDoc`,
which references the nixpkgs source path without string context on current
nixpkgs-unstable and emits a build-time warning.

## git

`home.stateVersion` is < 25.05, so the git module still defaults
`signing.format` to `"openpgp"`. It is set explicitly to silence the deprecation
warning — no signing key is configured, so the setting is inert.

## docker

Colima does **not** start at login: a VM's worth of RAM per session is wasteful.
Start on demand with `colima-up`. An idle auto-stop agent complements this.

## ssh

`authorized_keys` is intentionally **not** managed here. home-manager would
write it as a `/nix/store` symlink, which sshd's `StrictModes` rejects with
*"bad ownership or modes for directory /nix/store"*. Inbound keys are set via
`users.users.<name>.openssh.authorizedKeys.keys` in
`../darwin/default.nix` instead.
