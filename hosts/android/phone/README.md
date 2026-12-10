# phone — nix-on-droid on a stock (proot) Android phone

The shared host module for every phone that runs nix-on-droid under proot:
`honor`, `poco-m4-pro` and `redmi-note-10-pro`. `flake.nix` builds each one
with `mkProotPhone`, which pins the 25.11 inputs (see `../honor/README.md` for
why proot needs them).

It imports the bootstrap base from `../default.nix` and adds zsh, starship,
nixvim and `../../../modules/home/packages/cli.nix` through home-manager.

## nvim-notify

`nvim-notify` from the 25.11 nixpkgs is not in the binary cache for
`aarch64-linux`, so the phone builds it, and its Neovim require check fails
there: it loads `notify.integrations.fzf`, which pulls in fzf-lua, and fzf-lua
opens a socket that the check cannot get (nixpkgs skips the same module on
macOS for the same reason, nixpkgs#431458). The override here skips that one
optional module. It only affects the fzf integration, which this config does
not use.

## SSH (`sshd.nix`)

nix-on-droid has no service manager, so sshd is not started on its own.
Activation installs `~/.ssh/authorized_keys` from `sshKeys`, the same keys
the other machines trust. Run `sshd-start` in the Nix-on-Droid app to start
sshd on port 8022 (key login only). It creates the host key on first use and
does nothing if sshd is already running.

From any tailnet machine:

```sh
ssh -p 8022 nix-on-droid@<phone>.tail17c1ab.ts.net
```

The user name does not matter to sshd here: the whole proot runs as the app's
single Android user. sshd stops when Android kills the app, so keep the
Nix-on-Droid session open (its notification has an "Acquire wakelock" action).

## First setup on a new phone

1. Install Nix-on-Droid (`com.termux.nix`) from F-Droid and open it. Accept
   the default bootstrap.
2. In the app:

   ```sh
   nix-on-droid switch --flake github:maulanasdqn/infra.msdqn.dev#<phone>
   sshd-start
   ```

The phones need a 64-bit (`arm64-v8a`) Android. Nix-on-Droid has no 32-bit
build, which rules out the Galaxy A01 (see `../README.md`).
