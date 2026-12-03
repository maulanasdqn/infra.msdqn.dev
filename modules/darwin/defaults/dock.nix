{ config, lib, ... }:
let
  resetKeys = [
    "launchanim"
    "expose-animation-duration"
    "autohide-delay"
    "autohide-time-modifier"
    "show-recents"
    "mineffect"
    "minimize-to-application"
    "static-only"
  ];
in
{
  system.defaults.dock = {
    autohide = true;
    tilesize = 48;
  };

  system.activationScripts.postActivation.text = lib.mkAfter ''
    ${lib.concatMapStrings (key: ''
      sudo -u ${config.system.primaryUser} defaults delete com.apple.dock ${key} 2>/dev/null || true
    '') resetKeys}
    killall Dock 2>/dev/null || true
  '';
}
