{ username, ... }:
{
  home-manager.users.${username} = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          AddKeysToAgent = "yes";
        };
        "jl" = {
          HostName = "192.168.201.28";
          User = "mrscrapersupport";
          Port = 22;
        };
        "raspi" = {
          HostName = "raspi.tail17c1ab.ts.net";
          User = "ms";
        };
        "legion-go-s" = {
          HostName = "legion-go-s.tail17c1ab.ts.net";
          User = "deck";
        };
        "msdqn" = {
          HostName = "msdqn.tail17c1ab.ts.net";
          User = "root";
        };
        "poco-f3" = {
          HostName = "127.0.0.1";
          Port = 8022;
          User = "root";
          IdentityFile = "~/.ssh/poco-f3_ed25519";
          StrictHostKeyChecking = "no";
          UserKnownHostsFile = "/dev/null";
          LogLevel = "ERROR";
        };
      };
    };

  };
}
