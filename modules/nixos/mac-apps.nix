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

  services.udev.extraRules = ''
    SUBSYSTEM=="tty", ATTRS{idVendor}=="303a", MODE="0666"
    SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", MODE="0666"
    SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", MODE="0666"
  '';

  users.users.${username}.extraGroups = [ "dialout" ];

  home-manager.users.${username} = {
    imports = [ ../home/packages/dev.nix ];

    home.packages = with pkgs; [
      (callPackage ../../pkgs/helium-browser { })
      (callPackage ../../pkgs/herdr-app { })
      chromium
      microsoft-edge
      android-studio
      rpi-imager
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
