{
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./home.nix
  ];

  home = {
    sessionVariables = {
      VOLTA_HOME = "$HOME/.volta";
    };

    sessionPath = [
      "$HOME/.opencode/bin"
      "$HOME/.volta/bin"
    ];
  };

  targets.genericLinux = {
    enable = true;
    gpu.enable = false;
  };

  programs.zsh.shellAliases = {
    build-system = lib.mkForce "home-manager switch --flake ~/infra.msdqn.dev#legion-go-s";
  };

  nix.package = pkgs.nix;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
}
