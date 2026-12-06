{
  pkgs,
  claude-code,
  ...
}:

{
  imports = [
    ../../modules/home/zsh/hm.nix
    ../../modules/home/starship/hm.nix
    ../../modules/home/neovim/hm.nix
  ];

  home = {
    username = "deck";
    homeDirectory = "/home/deck";
    stateVersion = "25.11";

    packages = with pkgs; [
      claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default

      eza
      bat
      fzf
      zoxide
      ripgrep
      fd
      jq
      yq

      tmux

      nodejs_22
      pnpm

      lazygit
      gh
      delta

      ncdu
      duf
      bottom
      htop
      tldr

      just
      nixfmt
    ];

    sessionVariables = {
      EDITOR = "nvim";
    };

    sessionPath = [
      "$HOME/.local/bin"
    ];
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    signing.format = "openpgp";
    settings = {
      user.name = "maulanasdqn";
      user.email = "maulanasdqn@gmail.com";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
  };

  manual.manpages.enable = false;
  news.display = "silent";
}
