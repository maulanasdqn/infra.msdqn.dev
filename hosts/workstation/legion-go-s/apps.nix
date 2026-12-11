{
  pkgs,
  username,
  ...
}:
{
  imports = [
    ../../../modules/nixos/mac-apps.nix
    ../../../modules/darwin/android.nix
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.hack
  ];

  programs.nix-ld.enable = true;

  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  users.users.${username}.extraGroups = [ "docker" ];
}
