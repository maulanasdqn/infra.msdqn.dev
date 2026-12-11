{
  lib,
  fetchFromGitHub,
  buildLinux,
  ...
}@args:

let
  inherit (lib) versions;

  kernelVersion = "7.2.7";
  vendorVersion = "valve2";
  hash = "sha256-/Q0IFj1PtE/axM609bl5G4Ho1tdyL1rosn5DEcdZ4AA=";
in
buildLinux (
  args
  // rec {
    version = "${kernelVersion}-${vendorVersion}";

    extraMeta.branch = versions.majorMinor version;

    structuredExtraConfig = with lib.kernel; {

      DRM_AMDGPU_CIK = lib.mkForce no;
      DRM_AMDGPU_SI = lib.mkForce no;
      DRM_RADEON = no;

      SND_SOC_CS35L36 = no;
      SPI_AMD = module;

      PINCTRL_AMD = yes;

      SND_SOC_AMD_ACP5x = module;
      SND_SOC_AMD_VANGOGH_MACH = module;
      SND_SOC_WM_ADSP = module;
      SND_SOC_CS35L41 = module;
      SND_SOC_CS35L41_SPI = module;
      SND_SOC_NAU8821 = module;
      SND_SOC_MAX98388 = module;

      SND_SOC_AMD_ACP3x = no;
      SND_SOC_AMD_RENOIR = no;

      SND_AMD_ACP_CONFIG = module;
      SND_SOC_AMD_ACP_COMMON = module;
      SND_SOC_AMD_ACP_PCI = no;
      SND_AMD_ASOC_RENOIR = no;
      SND_AMD_ASOC_REMBRANDT = no;
      SND_SOC_AMD_MACH_COMMON = module;
      SND_SOC_AMD_LEGACY_MACH = no;

      SND_SOC_AMD_SOF_MACH = module;

      SND_SOC_SOF = module;
      SND_SOC_SOF_PROBE_WORK_QUEUE = yes;
      SND_SOC_SOF_IPC3 = yes;
      SND_SOC_SOF_IPC4 = yes;

      SND_SOC_SOF_AMD_TOPLEVEL = module;
      SND_SOC_SOF_AMD_COMMON = module;
      SND_SOC_SOF_AMD_RENOIR = no;
      SND_SOC_SOF_AMD_REMBRANDT = no;
      SND_SOC_SOF_AMD_VANGOGH = module;

      HID_STEAM = module;
      STEAM_FF = yes;

      LTRF216A = module;

      MFD_STEAMDECK = module;
      EXTCON_STEAMDECK = module;
      LEDS_STEAMDECK = module;
      SENSORS_STEAMDECK = module;

      DRM_AMD_COLOR_STEAMDECK = yes;

      LENOVO_WMI_GAMEZONE = module;
      LENOVO_WMI_TUNING = module;
      HID_LENOVO_GO = module;
      HID_LENOVO_GO_S = module;

      ZOTAC_ZONE_HID = module;
      ZOTAC_ZONE_PLATFORM = module;

      HID_ASUS_ALLY = module;
      ASUS_ARMOURY = module;
      ASUS_WMI_DEPRECATED_ATTRS = yes;

      HID_OXP = module;

      HID_MSI = module;

      HYPERVISOR_GUEST = lib.mkForce no;

      ZSWAP_DEFAULT_ON = yes;

      CFG80211_CERTIFICATION_ONUS = yes;
      ATH_REG_DYNAMIC_USER_REG_HINTS = yes;

      ATH11K_TRACING = yes;

      SYSFB_SIMPLEFB = lib.mkForce no;
      DRM_EFIDRM = no;
      DRM_VESADRM = no;

      SCHED_CLASS_EXT = yes;

      MITIGATION_CALL_DEPTH_TRACKING = no;

      JOYSTICK_XBOX_GIP = module;
      JOYSTICK_XBOX_GIP_FF = yes;

      DRM_PANIC = lib.mkForce no;

      LEDS_VALVE = module;

      RTW89_8852CU = module;
      RTW89_8922AU = module;
      RTW89_8852AU = module;
      RTW89_8852BU = module;
      RTW89_8851BU = module;
      RTW89_USB = module;

      DRM_AMD_DC_SI = lib.mkForce (option no);
      DRM_HYPERV = lib.mkForce (option no);
      DRM_PANIC_SCREEN = lib.mkForce (option no);
      DRM_PANIC_SCREEN_QR_CODE = lib.mkForce (option no);
      FB_HYPERV = lib.mkForce (option no);
      HYPERV = lib.mkForce (option no);
      INTEL_TDX_GUEST = lib.mkForce (option no);
      KVM_GUEST = lib.mkForce (option no);
      MOUSE_PS2_VMMOUSE = lib.mkForce (option no);
      NOVA_CORE = lib.mkForce (option no);
      PARAVIRT_TIME_ACCOUNTING = lib.mkForce (option no);
      TDX_GUEST_DRIVER = lib.mkForce (option no);
    };

    src = fetchFromGitHub {
      owner = "Jovian-Experiments";
      repo = "linux";
      rev = version;
      inherit hash;

      postFetch = ''
        (
        echo ":: Fixing-up EXTRAVERSION with actual tag"
        cd $out
        sed -i -e 's/^EXTRAVERSION =.*/EXTRAVERSION = -${vendorVersion}/g' Makefile
        )
      '';
    };
  }
  // (args.argsOverride or { })
)
