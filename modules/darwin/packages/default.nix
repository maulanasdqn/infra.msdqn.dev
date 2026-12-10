{
  pkgs,
  clan-core,
  claude-code,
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
    claude-code.packages.aarch64-darwin.claude-code
  ];
}
