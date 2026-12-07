{ config, lib, ... }:
let
  tailscale = lib.getExe' config.services.tailscale.package "tailscale";
in
{
  services.tailscale.enable = true;

  system.activationScripts.preActivation.text = lib.mkAfter ''
    if [ -e /Library/LaunchDaemons/sh.brew.tailscale.plist ]; then
      launchctl bootout system/sh.brew.tailscale 2>/dev/null || true
      rm -f /Library/LaunchDaemons/sh.brew.tailscale.plist
    fi
  '';

  system.activationScripts.postActivation.text = lib.mkAfter ''
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      [ -S /var/run/tailscaled.socket ] && break
      sleep 1
    done
    ${tailscale} set --ssh 2>/dev/null || echo "tailscale: daemon not reachable, Tailscale SSH not set" >&2
  '';
}
