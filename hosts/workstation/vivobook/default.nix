{
  config,
  lib,
  pkgs,
  username,
  enableTilingWM,
  ...
}:
{
  imports = [
    ./hardware.nix
    ./disk-config.nix
    ./peripherals.nix
    ./k8s.nix
    ../../../profiles/workstation.nix
  ];

  networking.hostName = "vivobook";

  system.stateVersion = lib.mkForce "27.05";

  services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "plasma";

  home-manager.users.${username}.imports = [
    ../../../modules/home/plasma/screenshot.nix
    ../../../modules/home/plasma/keyboard.nix
  ];

  security.pam.services.login.fprintAuth = lib.mkForce false;

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  services.logind.settings.Login = {
    HandleLidSwitch = lib.mkForce "lock";
    HandleLidSwitchExternalPower = lib.mkForce "lock";
    HandlePowerKey = lib.mkForce "lock";
    IdleAction = "ignore";
  };

  services.upower.criticalPowerAction = "PowerOff";

  environment.etc."xdg/powerdevilrc".text = ''
    [AC][SuspendAndShutdown]
    AutoSuspendAction=0
    LidAction=32
    PowerButtonAction=32

    [Battery][SuspendAndShutdown]
    AutoSuspendAction=0
    LidAction=32
    PowerButtonAction=32

    [LowBattery][SuspendAndShutdown]
    AutoSuspendAction=0
    LidAction=32
    PowerButtonAction=32

    [BatteryManagement]
    BatteryCriticalAction=8
  '';
}
