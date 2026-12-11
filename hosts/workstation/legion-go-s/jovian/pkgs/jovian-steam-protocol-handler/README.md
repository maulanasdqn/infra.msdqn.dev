# hosts/workstation/legion-go-s/jovian/pkgs/jovian-steam-protocol-handler

Builds `jovianPackages.jovian-steam-protocol-handler` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 5, at `writeShellScript "jovian-steam-protocol-handler" ''`:

  > FIXME: this is a hack, replace with a better implementation
  > Investigate magic socket?
