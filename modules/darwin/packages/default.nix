{
  pkgs,
  clan-core,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    gh
    glab
    clan-core.packages.aarch64-darwin.clan-cli
  ];
}
