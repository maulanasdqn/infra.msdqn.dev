# hosts/workstation/legion-go-s/pkgs/mangohud

Package definition used from `../overlay.nix`.

Taken from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `../COPYING`). See `../README.md` and the Game Mode section of `../../README.md`.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 2, at `mangohud'.overrideAttrs (old: {`:

  > we ship a newer mangohud base, but add some backports from vendor that are still not in there
