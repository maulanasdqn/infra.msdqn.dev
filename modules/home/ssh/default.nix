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
          StrictHostKeyChecking = "accept-new";
        };
        "legion-go-s" = {
          HostName = "legion-go-s.tail17c1ab.ts.net";
          User = "deck";
          StrictHostKeyChecking = "accept-new";
        };
        "msdqn" = {
          HostName = "msdqn.tail17c1ab.ts.net";
          User = "root";
          StrictHostKeyChecking = "accept-new";
        };
        "mac-m4" = {
          HostName = "mac-m4.tail17c1ab.ts.net";
          User = "ms";
          StrictHostKeyChecking = "accept-new";
        };
        "mac-m5" = {
          HostName = "mac-m5.tail17c1ab.ts.net";
          User = "ms";
          StrictHostKeyChecking = "accept-new";
        };
        "legion" = {
          HostName = "legion-go-s.tail17c1ab.ts.net";
          User = "deck";
          StrictHostKeyChecking = "accept-new";
        };
        "vivobook" = {
          HostName = "skylalaptop.tail17c1ab.ts.net";
          User = "msdqn";
          StrictHostKeyChecking = "accept-new";
        };
        "mrscraper34" = {
          HostName = "mrscraper34.tail923739.ts.net";
          User = "mrscraper34";
          StrictHostKeyChecking = "accept-new";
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
