{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkDefault
    mkIf
    mkMerge
    ;

  cfg = config.jovian.steam;
in
{
  config = mkIf cfg.enable (mkMerge [
    {
      warnings =
        [ ]
        ++
          lib.optional (!config.networking.networkmanager.enable)
            "The Steam Deck UI integrates with NetworkManager (networking.networkmanager.enable) which is not enabled. NetworkManager is required to complete the first-time setup process.";
    }
    {
      security.wrappers.gamescope = {
        owner = "root";
        group = "root";
        source = "${pkgs.jovianPackages.gamescope}/bin/gamescope";
        capabilities = "cap_sys_nice+pie";
      };

      security.wrappers.galileo-mura-extractor = {
        owner = "root";
        group = "root";
        source = "${pkgs.jovianPackages.galileo-mura}/bin/galileo-mura-extractor";
        setuid = true;
      };
    }
    {
      programs.steam = {
        enable = mkDefault true;
        package = pkgs.jovianPackages.steam;
      };

      boot.kernelModules = [ "ntsync" ];

      boot.kernel.sysctl."net.ipv4.tcp_mtu_probing" = true;

      hardware.graphics = {
        enable32Bit = true;
        extraPackages = [ pkgs.jovianPackages.gamescope-wsi ];
        extraPackages32 = [ pkgs.pkgsi686Linux.jovianPackages.gamescope-wsi ];
      };

      services.pulseaudio.support32Bit = true;
      hardware.steam-hardware.enable = mkDefault true;

      environment.systemPackages = [
        pkgs.jovianPackages.gamescope
        pkgs.jovianPackages.gamescope-session
        pkgs.jovianPackages.holo-polkit-helpers
        pkgs.jovianPackages.steamos-manager
        pkgs.scx.rustscheds
      ];

      systemd.packages = [
        pkgs.jovianPackages.dmemcg-booster
        pkgs.jovianPackages.gamescope-session
        pkgs.jovianPackages.powerbuttond
        pkgs.jovianPackages.steamos-manager
        pkgs.jovianPackages.vpower
      ];

      services.inputplumber = {
        enable = true;
        package = pkgs.jovianPackages.inputplumber;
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
      services.orca.enable = lib.mkDefault true;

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

      services.dbus.packages = [ pkgs.jovianPackages.steamos-manager ];

      services.displayManager.sessionPackages = [ pkgs.jovianPackages.gamescope-session ];

      services.logind.settings.Login = {
        HandlePowerKey = "ignore";
      };

      services.udev.packages = [
        pkgs.jovianPackages.powerbuttond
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
        // Jovian-NixOS/steam: Allow users to configure Wi-Fi in Deck UI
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

      jovian.steam.environment = {
        STEAM_ALLOW_DRIVE_ADOPT = mkDefault "0";
        STEAM_ALLOW_DRIVE_UNMOUNT = mkDefault "1";
      };
    }
  ]);
}
