# phone — nix-on-droid on a stock (proot) Android phone

The shared host module for every phone that runs nix-on-droid under proot:
`honor`, `poco-m4-pro` and `redmi-note-10-pro`. `flake.nix` builds each one
with `mkProotPhone`, which pins the 25.11 inputs (see `../honor/README.md` for
why proot needs them).

It imports the bootstrap base from `../default.nix` and, through
home-manager, `../../../modules/home/shared.nix`: the home config of every
computer (zsh, starship, nixvim with claudecode.nvim, tmux, git with LFS, the
ssh aliases, Herdr, the Docker and Laravel aliases, `cli.nix` and `dev.nix`).
Until 2026-12-11 it had only zsh, starship, nixvim and `cli.nix`.

`enableRust` and `enableGolang` come from `config.local.nix` like everywhere
else, so Rust is rustup here too; `enableVolta` is `false`, see
`../../../modules/home/packages/README.md`. Herdr is upstream's static
binary (`pkgs/herdr-bin`), because 25.11 has no `herdr` and the unstable
build links glibc 2.42, the proot problem described in `../honor/README.md`.

The full `activationPackage` cannot be evaluated off the phone:
nix-on-droid's activation calls `builtins.storePath` on the proot binary,
which exists only in the phone's store. The home-manager part can:
`nix eval --impure .#nixOnDroidConfigurations.<phone>.config.home-manager.config.home.activationPackage.drvPath`.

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

Pin the commit (`github:maulanasdqn/infra.msdqn.dev/<rev>#<phone>`) when
retrying right after a push: Nix caches what a `github:` branch points to for
an hour.

The first evaluation is slow under proot: about 20 minutes from the bootstrap
to a shell, then about 40 more for the first switch, which downloads 7.4 GB.

## Setting up over ADB

`poco-m4-pro` and `redmi-note-10-pro` were set up on 2026-12-10 without
touching the screen, from beast, which has both on USB (`adb devices`:
`ROB6K7AQJJJ7VGDA` and `29f6eaa3`):

- `adb install` the F-Droid APK (`com.termux.nix`, signed by F-Droid). MIUI
  answers with an "Install via USB" dialog that cancels itself after a few
  seconds; tap its Install button with `adb shell input tap` while it is up.
- Launch with `adb shell monkey -p com.termux.nix -c
  android.intent.category.LAUNCHER 1`, and answer the dialogs and the
  "set it up with flakes? (y/N)" prompt with `input tap` / `input text`.
  `uiautomator dump` gives the button bounds.
- Type the `nix-on-droid switch` and `sshd-start` commands the same way
  (`input text`, spaces as `%s`, then `input keyevent 66`).
- `adb shell dumpsys deviceidle whitelist +com.termux.nix` keeps Doze from
  suspending the app. The wakelock cannot be taken with `am startservice`
  (the action is not exported); expand the Nix notification and tap
  "Acquire wakelock" instead.

The Galaxy A01 and the POCO also listen on `adb tcpip` 5555 over the tailnet,
authorized only for the Legion Go S's adb key.

## Redmi Note 10 Pro: Private DNS and Tailscale

The Redmi runs a custom Android 16 ROM (Kali NetHunter, rooted) with Private
DNS set to `dns.quad9.net` in strict mode. With the Tailscale VPN up, it then
has no DNS at all ("Private DNS server cannot be accessed"), and Tailscale
cannot reach its control server either. The bootstrap and first switch ran
with Tailscale stopped. Either set Private DNS to automatic or turn off
"Use Tailscale DNS" in the Tailscale app on that phone.

The phones need a 64-bit (`arm64-v8a`) Android. Nix-on-Droid has no 32-bit
build, which rules out the Galaxy A01 (see `../README.md`).
