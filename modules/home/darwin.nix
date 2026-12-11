{
  username,
  enableLaravel ? false,
  enableRust ? false,
  enableVolta ? false,
  enableGolang ? false,
  sshKeys ? [ ],
  lib,
  ...
}:
{
  imports = [
    ./docker
    ./sops
    ./services
    ./wallpaper
  ];

  nixpkgs.config.allowUnfree = true;
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";
  home-manager.sharedModules = [
    { manual.manpages.enable = false; }
  ];
  home-manager.users.${username} = {
    imports = [ ./shared.nix ];
    home.stateVersion = "24.11";
    targets.darwin = {
      copyApps.enable = true;
      linkApps.enable = false;
    };
  };
}
