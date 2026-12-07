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

  determinateNix.customSettings = {
    max-jobs = "auto";
    cores = 4;
    max-substitution-jobs = 64;
    http-connections = 128;
    keep-going = true;
    warn-dirty = false;
    download-attempts = 3;
  };

  home-manager.users.${username}.home.packages = with pkgs; [
    awscli2
    kubectl
    k6
    uv
    grpcurl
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
    "minio-mc"
  ];

  homebrew.casks = [
    "gcloud-cli"
    "kitty"
  ];
}
