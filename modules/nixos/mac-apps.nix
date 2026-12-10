{
  pkgs,
  username,
  clan-core,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    glab
    clan-core.packages.${pkgs.stdenv.hostPlatform.system}.clan-cli
  ];

  systemd.packages = [ pkgs.pritunl-client ];
  systemd.services.pritunl-client.wantedBy = [ "multi-user.target" ];

  home-manager.users.${username} = {
    imports = [ ../home/packages/dev.nix ];

    home.packages = with pkgs; [
      chromium
      slack
      figma-linux
      pritunl-client
      postman
      teams-for-linux
      obs-studio
      proton-vpn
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
