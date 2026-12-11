{
  config,
  pkgs,
  ...
}:

{

  environment.packages = with pkgs; [
    git
    curl
    wget
    openssh
    zsh
    starship
    ncurses
    coreutils
    gnugrep
    gnused
    gawk
    findutils
    diffutils
    gnutar
    gzip
    xz
    bzip2
    gnupatch
    file
    which
    less
    procps
    util-linux
    inetutils
    iproute2
    netcat
    dnsutils
  ];

  environment.etcBackupExtension = ".bak";

  terminal.font = "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFontMono-Regular.ttf";

  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  time.timeZone = "Asia/Jakarta";

  system.stateVersion = "24.05";
}
