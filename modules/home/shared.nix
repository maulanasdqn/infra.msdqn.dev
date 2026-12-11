{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./packages/cli.nix
    ./packages/dev.nix
    ./zsh/hm.nix
    ./starship/hm.nix
    ./neovim/hm.nix
    ./neovim/plugins/claudecode.nix
    ./tmux/hm.nix
    ./git/hm.nix
    ./ssh/hm.nix
    ./herdr/hm.nix
    ./docker/hm.nix
    ./laravel/hm.nix
  ];

  config = lib.mkMerge [
    {
      manual.manpages.enable = false;
      programs.git.lfs.enable = true;
    }

    (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      home.sessionVariables.BROWSER = "helium-browser";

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
    })
  ];
}
