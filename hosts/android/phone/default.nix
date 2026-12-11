{
  config,
  pkgs,
  nixvim,
  nixpkgs,
  claude-code,
  enableRust,
  enableGolang,
  ...
}:

{
  imports = [

    ../default.nix
    ./sshd.nix
  ];

  user.shell = "${pkgs.zsh}/bin/zsh";

  nix.registry.nixpkgs.flake = nixpkgs;
  nix.nixPath = [ "nixpkgs=${nixpkgs}" ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {
      inherit
        nixvim
        claude-code
        enableRust
        enableGolang
        ;
      enableLaravel = false;
      enableVolta = false;
    };
    config = {
      imports = [
        ../../../modules/home/shared.nix
      ];
      home.stateVersion = "24.05";

      programs.nixvim.plugins.notify.package = pkgs.vimPlugins.nvim-notify.overrideAttrs {
        nvimSkipModules = [ "notify.integrations.fzf" ];
      };
    };
  };
}
