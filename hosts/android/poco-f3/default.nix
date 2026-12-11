{
  pkgs,
  ...
}:

{
  imports = [
    ../../../modules/home/shared.nix
  ];

  home = {
    username = "root";
    homeDirectory = "/data/local/nixhome";
    stateVersion = "24.05";

    sessionVariables = {
      NIX_SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      NIX_CONF_DIR = "/nix/etc";
      LANG = "C.UTF-8";
      LC_ALL = "C.UTF-8";
    };
  };

  programs.home-manager.enable = true;

  news.display = "silent";
}
