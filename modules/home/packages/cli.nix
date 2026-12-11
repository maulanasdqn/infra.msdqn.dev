{
  pkgs,
  lib,
  claude-code ? null,
  enableRust ? false,
  ...
}:
{

  home.packages =
    (lib.optional (claude-code != null) claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default)
    ++ (with pkgs; [

      eza
      bat
      fzf
      zoxide
      ripgrep
      fd
      jq
      yq
      just

      tmux

      nodejs_22
      pnpm
      bun
      go
      python3
    ])
    ++ lib.optionals (!enableRust) (
      with pkgs;
      [
        rustc
        cargo
        rustfmt
        clippy
        rust-analyzer
      ]
    )
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.gcc ]
    ++ (with pkgs; [

      docker-compose
      lazydocker

      lazygit
      gh
      delta

      ncdu
      duf
      procs
      bottom
      htop
      btop
      tldr
      fastfetch

      httpie
      xh

      p7zip
      unrar
      zip
      unzip

      imagemagick
      ffmpeg
    ]);
}
