{ pkgs, username, ... }:
{
  systemd.services.re4-cheat = {
    description = "Full health, ammo and money in Resident Evil 4 (2005)";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.python3}/bin/python3 ${./re4-cheat.py}";
      User = username;
      AmbientCapabilities = [ "CAP_SYS_PTRACE" ];
      CapabilityBoundingSet = [ "CAP_SYS_PTRACE" ];
      NoNewPrivileges = true;
      Restart = "on-failure";
      RestartSec = 10;
      Nice = 10;
    };
  };
}
