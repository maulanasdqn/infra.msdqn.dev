{
  lib,
  pkgs,
  username,
  ...
}:
{
  imports = [
    ./hardware.nix
    ./disk-config.nix
    ../../../modules/darwin/android.nix
    ../../../profiles/desktop.nix
    ./emulation
    ./gaming.nix
    ./background-services.nix
    ./re4-cheat
  ];

  networking.hostName = "legion-go-s";

  system.stateVersion = lib.mkForce "26.11";

  boot = {
    loader.timeout = 0;
    consoleLogLevel = 3;
    plymouth = {
      enable = true;
      theme = "bgrt";
    };
    kernelParams = [
      "quiet"
      "udev.log_level=3"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
      "systemd.show_status=auto"
      "vt.global_cursor_default=0"
      "mitigations=off"
    ];
  };

  boot.kernelPackages = pkgs.steamosPackages.linuxPackages;

  boot.kernelPatches = [
    {
      name = "legion-go-s-drivers";
      patch = null;
      structuredExtraConfig = with lib.kernel; {
        HID_LENOVO_GO_S = module;
        LENOVO_WMI_GAMEZONE = module;
        LENOVO_WMI_TUNING = module;
      };
    }
  ];

  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
    "vm.compaction_proactiveness" = 0;
    "kernel.nmi_watchdog" = 0;
  };

  boot.kernelModules = [
    "lenovo-wmi-gamezone"
    "lenovo-wmi-other"
  ];

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 4 * 1024;
    }
  ];

  programs.gamemode.enable = true;

  programs.gnupg.agent.enable = true;

  systemd.services.legion-go-s-max-power = {
    description = "Legion Go S maximum power: custom profile, firmware-max PPT, performance governor";
    wantedBy = [
      "multi-user.target"
      "post-resume.target"
    ];
    after = [
      "systemd-modules-load.service"
      "post-resume.target"
    ];
    serviceConfig.Type = "oneshot";
    path = [ pkgs.coreutils ];
    script = ''
      attrs=/sys/class/firmware-attributes/lenovo-wmi-other-0/attributes
      for _ in $(seq 1 20); do
        [ -e "$attrs/ppt_pl1_spl/current_value" ] && break
        sleep 0.5
      done

      for profile in /sys/class/platform-profile/*/profile; do
        echo custom > "$profile" || true
      done

      for ppt in ppt_pl1_spl ppt_pl2_sppt ppt_pl3_fppt; do
        if [ -e "$attrs/$ppt/max_value" ]; then
          cat "$attrs/$ppt/max_value" > "$attrs/$ppt/current_value" || true
        fi
      done

      for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
        echo performance > "$f" || true
      done
      for f in /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference; do
        echo performance > "$f" || true
      done
      echo 1 > /sys/devices/system/cpu/cpufreq/boost || true
    '';
  };

  services.desktopManager.plasma6.enable = true;

  services.flatpak.enable = true;

  systemd.services.flatpak-flathub = {
    description = "Add the Flathub remote";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      Restart = "on-failure";
      RestartSec = 30;
    };
    path = [ pkgs.flatpak ];
    script = ''
      if flatpak remotes --system --columns=name | ${pkgs.gnugrep}/bin/grep -qx flathub; then
        exit 0
      fi
      flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.systemPackages = with pkgs; [
    jq
    rsync
    unzip
    p7zip
    zenity
    xdg-utils
    wget
    pciutils
    usbutils
    python3
    xrandr
  ];

  hardware.bluetooth.enable = true;

  home-manager.users.${username} = import ./home.nix;
}
