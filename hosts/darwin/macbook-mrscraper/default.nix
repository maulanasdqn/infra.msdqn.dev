{ lib, ... }:
{
  networking = {
    computerName = "MacBook Mrscraper";
    hostName = "macbook-mrscraper";
    localHostName = "macbook-mrscraper";
  };

  nix-homebrew.autoMigrate = lib.mkForce true;
}
