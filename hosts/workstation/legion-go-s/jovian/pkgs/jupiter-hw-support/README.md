# hosts/workstation/legion-go-s/jovian/pkgs/jupiter-hw-support

Builds `jovianPackages.jupiter-hw-support`, `jovianPackages.steamdeck-firmware`, `jovianPackages.steamdeck-hw-theme`, `jovianPackages.holo-polkit-helpers` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 62, at `external = [ "umount" ];`:

  > we're using wrappers for these

- upstream line 70, at `"${builtins.unsafeDiscardStringContext "${systemd}/bin/systemd-run"}" = true;`:

  > pre-applied via patch
  > FIXME: why do we need to discard string context here?

### `firmware.nix`

- upstream line 11, at `libkrb5,`:

  > jupiter-biosupdate

- upstream line 33, at `h2offtWrapper = writeShellScript "h2offt-wrapper" ''`:

  > Very ugly wrapper to work around the hardcoded ESP path

- upstream line 76, at `libkrb5`:

  > auto patchelf

- upstream line 79, at `stdenv.cc.cc`:

  > libstdc++.so.6

### `polkit-helpers.nix`

- upstream line 72, at `"/usr/lib/hwsupport/jupiter-amp-control" = true;`:

  > this file is removed in latest versions of hwsupport

### `src.nix`

- upstream line 25, at `./0001-Jovian-Ensure-automounting-works-for-any-UID-1000-us.patch`:

  > Remove `deck` username assumption

- upstream line 27, at `./0001-steamos-automount-Harden-against-missing-run-media.patch`:

  > Minor fixes against silly environments

- upstream line 32, at `dontCheckForBrokenSymlinks = true;`:

  > broken symlinks will be filled in later
