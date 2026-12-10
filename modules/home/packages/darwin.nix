{ username, ... }:
{
  home-manager.users.${username}.imports = [ ./dev.nix ];
}
