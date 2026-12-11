# hosts/workstation/legion-go-s/jovian/pkgs/mesa-radv

Builds `jovianPackages.mesa-radv` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 27, at `mesonFlags = [`:

  > See https://github.com/Jovian-Experiments/PKGBUILDs-mirror/blob/jupiter-main/mesa-radv/PKGBUILD

- upstream line 33, at `"-D libunwind=disabled"`:

  > "-D intel-rt=enabled"

- upstream line 38, at `"-D gallium-drivers="`:

  > Jupiter specific options below:
