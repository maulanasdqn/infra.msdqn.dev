{ pkgs, ... }:
{
  users.users.decky = {
    group = "decky";
    home = "/var/lib/decky-loader";
    isSystemUser = true;
  };
  users.groups.decky = { };

  systemd.services.decky-loader = {
    description = "Steam Deck Plugin Loader";

    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    environment = {
      UNPRIVILEGED_USER = "decky";
      UNPRIVILEGED_PATH = "/var/lib/decky-loader";
      PLUGIN_PATH = "/var/lib/decky-loader/plugins";
    };

    preStart = ''
      mkdir -p "/var/lib/decky-loader/plugins"
      rm -rf "/var/lib/decky-loader/plugins/hide-slow-charger"
      cp -r ${./decky-plugins/hide-slow-charger} "/var/lib/decky-loader/plugins/hide-slow-charger"
      chmod -R u+w "/var/lib/decky-loader/plugins/hide-slow-charger"
      chown -R "decky:" "/var/lib/decky-loader"
    '';

    serviceConfig = {
      ExecStart = "${pkgs.steamosPackages.decky-loader}/bin/decky-loader";
      KillMode = "process";
      TimeoutStopSec = 45;
    };
  };
}
