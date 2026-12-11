# hosts/workstation/legion-go-s/jovian/modules/hardware/amd

`jovian.hardware.has.amd.gpu` — early KMS for `amdgpu` and a udev rule that lets Steam drive the backlight. Enabled on `legion-go-s`.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 56, at `hardware.enableRedistributableFirmware = true;`:

  > Firmware is required in stage-1 for early KMS.

- upstream line 60, at `services.udev.extraRules = ''`:

  > Enables brightness slider in Steam
