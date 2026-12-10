{ lib, username, ... }:
{
  networking = {
    computerName = "Mac mini Mrscraper";
    hostName = "macmini-mrscraper";
    localHostName = "macmini-mrscraper";
  };

  homebrew.casks = [
    "microsoft-edge"
  ];

  determinateNix.customSettings = {
    http2 = false;
  };

  power.sleep.display = lib.mkForce "never";

  home-manager.users.${username}.targets.darwin.currentHostDefaults."com.apple.screensaver".idleTime =
    0;

  launchd.daemons.pmset-never-sleep = {
    serviceConfig = {
      Label = "com.local.pmset-never-sleep";
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          /usr/bin/pmset -a sleep 0 disablesleep 1 \
            standby 0 autopoweroff 0 hibernatemode 0 powernap 0
        ''
      ];
      RunAtLoad = true;
    };
  };
}
