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
    ../../../modules/nixos/mac-apps.nix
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

  environment.systemPackages = with pkgs; [
    rpi-imager
    minicom
    picocom
    nmap
    libgpiod
    esptool
    espflash
    cargo-generate
    ldproxy
    openocd
    probe-rs-tools
    usbutils
    screen
  ];

  services.udev.extraRules = ''
    SUBSYSTEM=="tty", ATTRS{idVendor}=="303a", MODE="0666"
    SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", MODE="0666"
    SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", MODE="0666"
  '';

  users.users.${username}.extraGroups = [ "dialout" ];
}
