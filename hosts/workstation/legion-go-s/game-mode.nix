{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  inherit (lib)
    mkDefault
    mkIf
    mkMerge
    ;
  steamos = pkgs.steamosPackages;
in
{
  security.wrappers.gamescope = {
    owner = "root";
    group = "root";
    source = "${steamos.gamescope}/bin/gamescope";
    capabilities = "cap_sys_nice+pie";
  };

  security.wrappers.galileo-mura-extractor = {
    owner = "root";
    group = "root";
    source = "${steamos.galileo-mura}/bin/galileo-mura-extractor";
    setuid = true;
  };

  programs.steam = {
    enable = mkDefault true;
    package = steamos.steam;
  };

  boot.kernelModules = [ "ntsync" ];

  boot.kernel.sysctl."net.ipv4.tcp_mtu_probing" = true;

  hardware.graphics = {
    enable32Bit = true;
    extraPackages = [ steamos.gamescope-wsi ];
    extraPackages32 = [ pkgs.pkgsi686Linux.steamosPackages.gamescope-wsi ];
  };

  services.pulseaudio.support32Bit = true;
  hardware.steam-hardware.enable = mkDefault true;

  environment.systemPackages = [
    steamos.gamescope
    steamos.gamescope-session
    steamos.holo-polkit-helpers
    steamos.steamos-manager
    pkgs.scx.rustscheds
  ];

  systemd.packages = [
    steamos.dmemcg-booster
    steamos.gamescope-session
    steamos.powerbuttond
    steamos.steamos-manager
    steamos.vpower
  ];

  services.inputplumber = {
    enable = true;
    package = steamos.inputplumber;
  };

  systemd.services.scx = {
    description = "SCX scheduler daemon";
    wantedBy = lib.mkForce [ ];
    unitConfig = {
      ConditionPathIsDirectory = "/sys/kernel/sched_ext";
      StartLimitIntervalSec = 30;
      StartLimitBurst = 2;
    };
    environment = {
      SCX_SCHEDULER = "scx_lavd";
      SCX_FLAGS = "";
    };
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.bash}/bin/bash -c 'exec ${pkgs.scx.rustscheds}/bin/\${SCX_SCHEDULER_OVERRIDE:-$SCX_SCHEDULER} \${SCX_FLAGS_OVERRIDE:-$SCX_FLAGS}'";
      Restart = "on-failure";
    };
  };

  services.orca.enable = mkDefault true;

  systemd.user.services.orca.serviceConfig.EnvironmentFile = "%t/gamescope-environment";

  systemd.user.services.steamos-manager = {
    overrideStrategy = "asDropin";
    wantedBy = [ "gamescope-session.service" ];
  };

  systemd.user.services.steamos-powerbuttond = {
    overrideStrategy = "asDropin";
    wantedBy = [ "gamescope-session.service" ];
  };

  systemd.services.steamos-manager = {
    overrideStrategy = "asDropin";
    after = [ "inputplumber.service" ];
    path = [
      "/run/wrappers/"
    ];

    wantedBy = [ "multi-user.target" ];
  };

  systemd.services.dmemcg-booster-system = {
    overrideStrategy = "asDropin";
    wantedBy = [ "multi-user.target" ];
  };

  systemd.user.services.dmemcg-booster-user = {
    overrideStrategy = "asDropin";
    wantedBy = [ "graphical-session-pre.target" ];
  };

  systemd.services.vpower = {
    overrideStrategy = "asDropin";
    wantedBy = [ "graphical.target" ];
  };

  services.dbus.packages = [ steamos.steamos-manager ];

  services.displayManager = {
    sessionPackages = [ steamos.gamescope-session ];
    autoLogin = {
      enable = true;
      user = username;
    };
    sddm = {
      enable = true;
      autoLogin.relogin = true;
      wayland.enable = true;
    };
    defaultSession = "gamescope-wayland";
  };

  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
  };

  services.udev.packages = [
    steamos.powerbuttond
  ];

  services.udev.extraRules = ''
    # USB devices and topological children
    SUBSYSTEMS=="usb", TAG+="uaccess"

    # HID devices over hidraw
    KERNEL=="hidraw*", TAG+="uaccess"

    # Steam Controller udev write access
    KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"
  '';

  services.upower = {
    allowRiskyCriticalPowerAction = true;
    criticalPowerAction = "Ignore";
  };

  security.polkit.extraConfig = ''
    // Allow users to configure Wi-Fi from the Steam UI
    polkit.addRule(function(action, subject) {
      if (
        action.id.indexOf("org.freedesktop.NetworkManager") == 0 &&
        subject.isInGroup("users") &&
        subject.local &&
        subject.active
      ) {
        return polkit.Result.YES;
      }
    });
  '';

  security.pam.loginLimits = [
    {
      item = "nice";
      type = "hard";
      domain = "*";
      value = "-8";
    }
  ];

  systemd.services.display-manager.serviceConfig.ExecStartPre =
    "-${pkgs.coreutils}/bin/rm /etc/sddm.conf.d/zzt-steamos-temp-login.conf";

  environment.etc."sddm.conf.d/holo.conf".text = "";

  systemd.user.services.steam-desktop-session = {
    wants = [ "steamos-manager.service" ];
    after = [ "steamos-manager.service" ];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${steamos.steamos-manager}/bin/steamosctl set-default-desktop-session plasma.desktop";
    };

    wantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.steamos-manager-session-cleanup = {
    overrideStrategy = "asDropin";
    wantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.gamescope-session = {
    overrideStrategy = "asDropin";

    environment = mkMerge (
      [
        {
          PATH = lib.mkForce null;
        }
      ]
      ++ (map
        (
          var:
          (mkIf (config.environment.variables ? "${var}") {
            "${var}" = mkDefault config.environment.variables."${var}";
          })
        )
        [
          "XKB_DEFAULT_LAYOUT"
          "XKB_DEFAULT_OPTIONS"
          "XKB_DEFAULT_MODEL"
          "XKB_DEFAULT_RULES"
          "XKB_DEFAULT_VARIANT"
        ]
      )
    );

    restartIfChanged = false;
  };

  xdg.portal.configPackages = mkDefault [ steamos.gamescope-session ];

  systemd.services.steam-updater-splash = {
    enable = true;
    unitConfig.ConditionPathIsDirectory = "/run";
    before = [ "display-manager.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      set +e
      (
      set -e
      mkdir -p /run/steam-updater
      ${steamos.jovian-updater-logo-helper}/bin/jovian-updater-logo-helper --bgrt /run/steam-updater/splash.png
      )
      true
    '';
  };

  environment.etc."xdg/gamescope-session/environment".text = mkMerge [
    "export STEAM_ALLOW_DRIVE_ADOPT=0\nexport STEAM_ALLOW_DRIVE_UNMOUNT=1"
    (lib.mkAfter ''
      # Actually tell the session to use the splash we just made. If it was made.
      if test -e "/run/steam-updater/splash.png"; then
        export STEAM_UPDATEUI_PNG_BACKGROUND="/run/steam-updater/splash.png"
      else
        echo "Warning: steam-splash.png was not generated as expected... keeping auto-picked splash."
      fi
    '')
  ];
}
