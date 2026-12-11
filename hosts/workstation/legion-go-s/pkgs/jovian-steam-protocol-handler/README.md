# hosts/workstation/legion-go-s/pkgs/jovian-steam-protocol-handler

Builds `steamosPackages.jovian-steam-protocol-handler` (see `../overlay.nix`).

Taken from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `../COPYING`). See `../README.md` and the Game Mode section of `../../README.md`.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 5, at `writeShellScript "jovian-steam-protocol-handler" ''`:

  > FIXME: this is a hack, replace with a better implementation
  > Investigate magic socket?
