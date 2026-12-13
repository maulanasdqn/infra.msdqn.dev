{
  pkgs,
  ...
}:

{
  imports = [
    ../../../modules/home/shared.nix
    ../../../modules/home/plasma/screenshot.nix
    ../../../modules/home/plasma/keyboard.nix
  ];

  home = {
    username = "deck";
    homeDirectory = "/home/deck";
    stateVersion = "25.11";

    packages = with pkgs; [
      lsfg-vk
    ];
  };

  programs.home-manager.enable = true;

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

  news.display = "silent";
}
