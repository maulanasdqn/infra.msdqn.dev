# hosts/workstation/legion-go-s/pkgs/steamos-manager

Builds `steamosPackages.steamos-manager` (see `../overlay.nix`).

Taken from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `../COPYING`). See `../README.md` and the Game Mode section of `../../README.md`.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 36, at `doCheck = false;`:

  > tests assume Steam Deck hardware and FHS paths

- upstream line 54, at `./disable-ftrace.patch`:

  > FIXME: build steamos-log-submitter and reenable this maybe?
