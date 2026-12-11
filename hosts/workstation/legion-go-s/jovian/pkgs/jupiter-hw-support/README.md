# hosts/workstation/legion-go-s/jovian/pkgs/jupiter-hw-support

Builds `jovianPackages.jupiter-hw-support`, `jovianPackages.steamdeck-firmware`, `jovianPackages.steamdeck-bios-fwupd`, `jovianPackages.steamdeck-hw-theme`, `jovianPackages.holo-polkit-helpers` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `bios-fwupd.nix`

- upstream line 1, at `{`:

  > To install the BIOS update:
  >
  > 1. Disable Secure Boot, or have a `fwupd-efi` with `fwupdx64.efi.signed`.
  > 2. Set `OnlyTrusted=false` in `/etc/fwupd/daemon.conf`.
  >    (WARNING: This may make your device less secure!)
  > 3. Run `sudo fwupdmgr install /path/to/bios.cab`

- upstream line 15, at `boards ? [`:

  > The following parameters are for your enjoyment of flashing custom/older BIOSes:

- upstream line 17, at `boards ? [`:

  > Board prefixes to build the output for.

- upstream line 19, at `"F7A"`:

  > Jupiter

- upstream line 20, at `"F7G"`:

  > Galileo

- upstream line 23, at `biosSource ? callPackage ./src.nix { },`:

  > Directory containing the BIOS files.

- upstream line 26, at `releaseDate ? "1970-01-01",`:

  > The release date of the BIOS for the fwupd manifest.

- upstream line 29, at `packageVersion ? jupiter-hw-support.src.version,`:

  > The human-readable version for the package.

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
