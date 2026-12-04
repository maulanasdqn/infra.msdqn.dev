{
  pkgs,
  lib,
  username,
  ...
}:
{
  networking = {
    computerName = "MacBook Mrscraper";
    hostName = "macbook-mrscraper";
    localHostName = "macbook-mrscraper";
  };

  nix-homebrew.autoMigrate = lib.mkForce true;

  home-manager.users.${username}.home.packages = with pkgs; [
    awscli2
    kubectl
    k6
    uv
    grpcurl
    minio-client
    cargo-zigbuild
    nasm
    duti
    tree-sitter
    go
    nixfmt
    opencode
  ];

  homebrew.brews = [
    "postgresql@17"
    "php@8.3"
    "gstreamer"
  ];

  homebrew.casks = [
    "gcloud-cli"
    "kitty"
  ];
}
