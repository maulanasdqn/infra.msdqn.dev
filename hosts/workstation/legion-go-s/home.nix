{
  pkgs,
  claude-code,
  ...
}:

{
  imports = [
    ../../../modules/home/zsh/hm.nix
    ../../../modules/home/starship/hm.nix
    ../../../modules/home/neovim/hm.nix
    ../../../modules/home/herdr/hm.nix
  ];

  home = {
    username = "deck";
    homeDirectory = "/home/deck";
    stateVersion = "25.11";

    packages = with pkgs; [
      claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
      opencode
      wl-clipboard
      xclip

      (callPackage ../../../pkgs/helium-browser { })
      (callPackage ../../../pkgs/herdr-app { })

      eza
      bat
      fzf
      zoxide
      ripgrep
      fd
      jq
      yq
      lsb-release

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

      lsfg-vk
    ];

    sessionVariables = {
      EDITOR = "nvim";
      BROWSER = "helium-browser";
    };

    sessionPath = [
      "$HOME/.local/bin"
    ];
  };

  programs.home-manager.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      };
      "vivobook" = {
        HostName = "vivobook.tail17c1ab.ts.net";
        User = "ms";
        StrictHostKeyChecking = "accept-new";
      };
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "helium.desktop";
      "x-scheme-handler/http" = "helium.desktop";
      "x-scheme-handler/https" = "helium.desktop";
      "x-scheme-handler/about" = "helium.desktop";
      "x-scheme-handler/unknown" = "helium.desktop";
      "application/xhtml+xml" = "helium.desktop";
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };

  xdg.configFile."mimeapps.list".force = true;

  xdg.desktopEntries.return-to-gaming-mode = {
    name = "Return to Gaming Mode";
    exec = "steamosctl switch-to-game-mode";
    icon = "steam";
    categories = [ "Game" ];
  };

  home.file."Desktop/Return to Gaming Mode.desktop" = {
    executable = true;
    text = ''
      [Desktop Entry]
      Type=Application
      Name=Return to Gaming Mode
      Exec=steamosctl switch-to-game-mode
      Icon=steam
      Terminal=false
    '';
  };

  xdg.configFile."lsfg-vk/conf.toml".text = ''
    version = 2

    [global]
    allow_fp16 = true

    [[profile]]
    name = "2x quality"
    active_in = []
    multiplier = 2
    flow_scale = 1.0
    performance_mode = false
    pacing = "vsync"
  '';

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
