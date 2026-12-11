# hosts/workstation/legion-go-s/jovian/pkgs/linux

Builds `jovianPackages.linux` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 20, at `extraMeta.branch = versions.majorMinor version;`:

  > branchVersion needs to be x.y

- upstream line 24, at `DRM_AMDGPU_CIK = lib.mkForce no;`:

  >
  > From the downstream packaging
  > -----------------------------

- upstream line 29, at `DRM_AMDGPU_CIK = lib.mkForce no;`:

  >
  > Neptune stuff

- upstream line 33, at `DRM_AMDGPU_CIK = lib.mkForce no;`:

  >
  > Disable Radeon, SI and CIK support since not required for Vangogh GPU

- upstream line 40, at `SND_SOC_CS35L36 = no;`:

  > Doesn't build on latest tag, not used in neptune hardware (?)

- upstream line 42, at `SPI_AMD = module;`:

  > Update this to =y to workaround initialization issues and deadlocks when loaded as module
  > The cs35l41 / acp5x drivers in EV2 fail IRQ initialization with this set to =y, changed back

- upstream line 45, at `PINCTRL_AMD = yes;`:

  > Jovian: not a real option?
  > CONFIG_I2C_AMD=m;

- upstream line 48, at `PINCTRL_AMD = yes;`:

  > Works around issues with the touchscreen driver

- upstream line 60, at `SND_SOC_AMD_RENOIR = no;`:

  > Jovian: unused?
  > SND_SOC_AMD_RV_RT5682_MACH = no;

- upstream line 63, at `SND_AMD_ACP_CONFIG = module;`:

  > Jovian: unused?
  > SND_SOC_AMD_RENOIR_MACH = no;

- upstream line 68, at `SND_SOC_AMD_ACP_PCI = no;`:

  > Jovian: unused?
  > SND_SOC_AMD_ACP_PDM = no;
  > SND_SOC_AMD_ACP_I2S = no;
  > SND_SOC_AMD_ACP_PCM = no;

- upstream line 79, at `SND_SOC_SOF = module;`:

  > Jovian: removed in 7.2
  > SND_SOC_AMD_RPL_ACP6x = no;

- upstream line 85, at `SND_SOC_SOF_IPC4 = yes;`:

  > Jovian: renamed from _INTEL_
  > https://github.com/Jovian-Experiments/linux/commit/e31b20c2f0c2e561e7b1bf671fe38bd5d83a496f

- upstream line 95, at `HID_STEAM = module;`:

  > Steam Deck HID driver

- upstream line 99, at `LTRF216A = module;`:

  > Enable Ambient Light Sensor

- upstream line 102, at `MFD_STEAMDECK = module;`:

  > Enable Steam Deck MFD driver, replaces Jupiter ACPI platform driver (CONFIG_JUPITER)

- upstream line 108, at `DRM_AMD_COLOR_STEAMDECK = yes;`:

  > Enable support for AMDGPU color calibration features

- upstream line 113, at `HID_LENOVO_GO = module;`:

  > Jovian: renamed
  > LENOVO_LEGOS_HID = module;

- upstream line 125, at `HID_OXP = module;`:

  > enable OneXPlayer HID driver

- upstream line 128, at `HID_MSI = module;`:

  > enable MSI Claw RGB controller driver

- upstream line 131, at `HYPERVISOR_GUEST = lib.mkForce no;`:

  > PARAVIRT options have overhead, even on bare metal boots. They can cause
  > spinlocks to not be inlined as well. Either way, we don't intend to run this
  > kernel as a guest, so this also clears out a whole bunch of
  > virtualization-specific drivers.

- upstream line 137, at `ZSWAP_DEFAULT_ON = yes;`:

  > Disable some options enabled in ArchLinux 6.1.12-arch1 config
  > Jovian: we do have Rust, and we can't lie about it
  > HAVE_RUST = no;

- upstream line 141, at `ZSWAP_DEFAULT_ON = yes;`:

  > This has been disabled upstream since 6.11.8-arch1
  > See: https://gitlab.archlinux.org/archlinux/packaging/packages/linux/-/commit/1a06ca984333093fb12cbbff275da31fa2bc5f6c

- upstream line 145, at `CFG80211_CERTIFICATION_ONUS = yes;`:

  > Build as module to experiment with toggling
  > Jovian: NixOS pulls it in as y always
  > TCG_TPM = module;

- upstream line 149, at `CFG80211_CERTIFICATION_ONUS = yes;`:

  > Per Colin at Quectel

- upstream line 153, at `ATH11K_TRACING = yes;`:

  > Enable ath11k tracing for wifi debugging

- upstream line 156, at `SYSFB_SIMPLEFB = lib.mkForce no;`:

  > Disable simple-framebuffer to fix logo regression

- upstream line 161, at `SCHED_CLASS_EXT = yes;`:

  > Enable Extensible Scheduling Class

- upstream line 164, at `MITIGATION_CALL_DEPTH_TRACKING = no;`:

  > Disable call depth tracking speculative execution vulnerability mitigation
  > Jovian: renamed

- upstream line 168, at `JOYSTICK_XBOX_GIP = module;`:

  > Xbox GIP driver

- upstream line 171, at `DRM_PANIC = lib.mkForce no;`:

  > Jovian: removed in 7.2
  > JOYSTICK_XBOX_GIP_LEDS = yes;

- upstream line 174, at `DRM_PANIC = lib.mkForce no;`:

  > Disable drm panic screen

- upstream line 177, at `LEDS_VALVE = module;`:

  > Enable Valve LEDs driver

- upstream line 180, at `RTW89_8852CU = module;`:

  > Enable realtek dongle for Steam Frame

- upstream line 188, at `DRM_AMD_DC_SI = lib.mkForce (option no);`:

  > Jovian: fix fallout from the vendor-set options

- upstream line 209, at `postFetch = ''`:

  > Sometimes the vendor doesn't update the EXTRAVERSION tag.
  > Let's fix it up in post.
  > ¯\_(ツ)_/¯
  > Also, `postPatch` on the kernel doesn't compose in `buildLinux`.
  > ¯\_(ツ)_/¯
