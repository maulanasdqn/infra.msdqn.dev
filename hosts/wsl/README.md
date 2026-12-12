# wsl — NixOS-WSL

`nixosConfigurations.wsl`, built by `mkWsl` in `lib/default.nix`. It is a
plain `nixosSystem`, not a clan machine, and no device runs it at the moment:
the Windows laptop it was meant for was reinstalled as the NixOS `vivobook`,
and it never had WSL. It is kept so a future Windows machine can use it
without starting over.

`default.nix` imports `profiles/base.nix` and adds what WSL needs:

- `wsl.*`: the default user, Start-menu launchers, `/mnt` automount and the
  Windows `PATH`
- systemd-boot and EFI variables off, because Windows boots the distro
- uid 1001 for the user, and Docker without starting on boot
- nix-ld and a few build tools

The user's home is `modules/home/wsl.nix`, which imports
`modules/home/shared.nix`, the same home config as every computer and phone.
Until 2026-12-12 it had its own list of 47 packages instead. The move removed
only home-manager's reference man page, which `shared.nix` turns off
everywhere, and the `GOPATH=$HOME/go` variable, which is Go's default anyway.

The GUI apps from `modules/nixos/mac-apps.nix` are not imported. `shared.nix`
still points `BROWSER` and the `xdg.mimeApps` handlers at Helium on every
Linux machine, and WSL has no Helium. Set `BROWSER` here (for example to
`wslview`) if a link ever needs to open from WSL.
