# hosts/workstation/legion-go-s/jovian/pkgs/mangohud

Package definition used from `../../overlay.nix`.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 2, at `mangohud'.overrideAttrs (old: {`:

  > we ship a newer mangohud base, but add some backports from vendor that are still not in there
