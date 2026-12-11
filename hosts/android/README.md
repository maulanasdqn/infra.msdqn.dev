# Android (nix-on-droid)

Shared nix-on-droid base: packages, the nix-env shim, timezone and
stateVersion. Host-specific config lives in subdirectories.

## Two kinds of Android host

Not every phone here is a nix-on-droid host, and `default.nix` only applies to
the ones that are.

| Host      | Device                | Nix runs             | Imports `default.nix` |
| --------- | --------------------- | -------------------- | --------------------- |
| `honor`   | HONOR X9c (BRP-NX1)   | nix-on-droid / proot | yes, through `phone/` |
| `poco-m4-pro` | POCO M4 Pro (`fleur`) | nix-on-droid / proot | yes, through `phone/` |
| `redmi-note-10-pro` | Redmi Note 10 Pro (`sweet`) | nix-on-droid / proot | yes, through `phone/` |
| `poco-f3` | POCO F3 (`alioth`)    | natively at `/nix`   | **no**                |

The three proot phones share one module, `phone/`, which also gives them sshd
on port 8022. The Redmi is rooted (custom Android 16 ROM) and could run Nix
natively like `poco-f3`; it uses proot for now, the same as the others.

The Galaxy A01 (`SM-A015F`, tailnet `galaxy-a01`) cannot be a Nix host: its
Android is 32-bit only (`armeabi-v7a`), and Nix-on-Droid ships no 32-bit
build. A native armv7 Nix would have no binary cache, and the phone has
1.8 GB of RAM and 2.7 GB free.

`honor` has a permanently locked bootloader, so proot is the only option.
`poco-f3` is unlocked and rooted, so `/nix` is a real bind mount and Nix runs
without proot — which also frees it from the 25.11 pinning `honor` needs, since
the glibc 2.42 breakage is a proot bug.

Because this file sets nix-on-droid-only options (`environment.packages`,
`terminal.font`, `system.stateVersion`), `poco-f3` cannot import it; it is a
standalone `homeManagerConfiguration` under `nix.homeConfigurations` instead of
`nixOnDroidConfigurations`. See `poco-f3/README.md`.

## Bootstrap essentials only

This layer stays minimal. Everything else comes from
`../../modules/home/shared.nix`, the home config every computer imports, so
the phones have the same shell, editor, tmux, git, ssh aliases, Herdr and
tool lists as the desktops without duplicating them here.

Included at this level: `clear`, `tput` and terminfo (needed by
zsh/starship/TUIs), plus JetBrainsMono Nerd Font for the terminal app.

It also carries the base utilities every computer gets from its operating
system: GNU grep, sed, awk, find and diff, tar and the compressors, `file`,
`which`, `less`, procps (`ps`, `top`, `free`), util-linux, inetutils
(`hostname`, `ping`), iproute2, netcat and the DNS tools. Nix-on-Droid's
proot hides Android's own toybox, so before 2026-12-11 the phones had only
`coreutils`, and oh-my-zsh, which calls `grep`, `sed` and `awk`, failed in
places. They live here rather than in `modules/home/shared.nix` because on the
Macs GNU grep and sed would shadow the BSD tools macOS ships. Same
family as the desktop/hyprland setup; the **Mono** variant keeps icon glyphs
cell-width.

## Historical note

A previous `fixNixEnvPty` activation hack wrapped `nix-env` to work around a PTY
issue. It is gone — see `honor/README.md` for the pinning that replaced the need
for it.
