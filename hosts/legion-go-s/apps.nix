{
  pkgs,
  username,
  clan-core,
  ...
}:
{
  imports = [ ../../modules/darwin/android.nix ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.hack
  ];

  environment.systemPackages = with pkgs; [
    glab
    clan-core.packages.${pkgs.stdenv.hostPlatform.system}.clan-cli
  ];

  programs.nix-ld.enable = true;

  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  users.users.${username}.extraGroups = [ "docker" ];

  systemd.packages = [ pkgs.pritunl-client ];
  systemd.services.pritunl-client.wantedBy = [ "multi-user.target" ];

  home-manager.users.${username} = {
    imports = [ ../../modules/home/packages/dev.nix ];

    home.packages = with pkgs; [
      chromium
      slack
      figma-linux
      pritunl-client
      postman
      teams-for-linux
      obs-studio
      protonvpn-gui
      proton-pass
      discord
      kitty
      mitmproxy

      postgresql_17
      php83
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
      gst_all_1.gst-plugins-ugly
      apktool
      jadx
      llama-cpp-vulkan
      maven
      poppler-utils
      shaderc

      docker-compose
    ];
  };
}
