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

  security.pam.services.login.fprintAuth = lib.mkForce false;

}
