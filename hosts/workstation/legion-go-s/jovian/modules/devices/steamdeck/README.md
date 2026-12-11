# hosts/workstation/legion-go-s/jovian/modules/devices/steamdeck

`jovian.devices.steamdeck.*` — Valve Steam Deck (Jupiter/Galileo) hardware: kernel, firmware updaters, fan control, controller, sound DSP, display mura correction. **Not enabled on `legion-go-s`**: it is Steam Deck hardware only.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `controller.nix`

- upstream line 30, at `services.udev.extraRules = lib.optionalString (!config.hardware.steam-hardware.enable) ''`:

  > Necessary for the controller parts to work correctly.

### `default.nix`

- upstream line 1, at `{ config, lib, ... }:`:

  > Steam Deck-specific configurations
  >
  > jovian.devices.steamdeck

### `fan-control.nix`

- upstream line 8, at `let`:

  > Userspace fan control

- upstream line 44, at `StandardOutput = "null";`:

  > disable debug journal logging

### `firmware.nix`

- upstream line 1, at `{`:

  > BIOS/Firmware updates

### `hw-support.nix`

- upstream line 8, at `let`:

  > Misc. settings set-up by the hw-support package

- upstream line 46, at `"hid-multitouch"`:

  > Touch

- upstream line 52, at `"usbhid"`:

  > Gamepad

- upstream line 65, at `"spi_amd.speed_dev=1"`:

  > From grub-steamos in jupiter-hw-support
  >  - https://github.com/Jovian-Experiments/jupiter-hw-support/blob/jupiter-20231212.1/etc/default/grub-steamos

- upstream line 71, at `services.udev.extraRules = ''`:

  > Galileo specific rules for brightness control

### `kernel.nix`

- upstream line 35, at `boot.kernelModules = [`:

  > see https://github.com/Jovian-Experiments/steamos-customizations-jupiter/blob/jupiter-20241107.1/misc/modules-load.d/hid-preload.conf

- upstream line 40, at `boot.kernelParams = [ "fbcon=rotate:1" ];`:

  > Deck specific, not needed on latest non-vendor kernels

- upstream line 43, at `jovian.workarounds.ignoreMissingKernelModules = mkDefault true;`:

  > Ensures modules missing from the vendor kernel don't cause a generation build failure.

### `workarounds.nix`

- upstream line 28, at `internal = true;`:

  > Don't expose to users.

- upstream line 36, at `systemd.tmpfiles.settings."99-jovian"."/sys/firmware/dmi/tables/*".z.mode = "444";`:

  > z - adjust permissions
