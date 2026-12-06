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
    ../../profiles/base.nix
  ];

  networking.hostName = "legion-go-s";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  jovian = {
    hardware.has.amd.gpu = true;

    steam = {
      enable = true;
      autoStart = true;
      user = username;
      desktopSession = "plasma";
    };

    decky-loader.enable = true;
  };

  boot.kernelPackages = pkgs.jovianPackages.linuxPackages;

  boot.kernelParams = lib.mkAfter [ "amdgpu.dcdebugmask=0x60000" ];

  services.desktopManager.plasma6.enable = true;

  hardware.bluetooth.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.tailscale = {
    enable = true;
    openFirewall = true;
    extraSetFlags = [ "--ssh" ];
  };

  home-manager.users.${username} = import ./home.nix;
}
