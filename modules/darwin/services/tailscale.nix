{ config, lib, ... }:
let
  tailscale = "${config.homebrew.prefix}/bin/tailscale";
in
{
  environment.etc."resolver/tail17c1ab.ts.net".text = ''
    nameserver 100.100.100.100
  '';

  environment.etc."resolver/tail923739.ts.net".text = ''
    nameserver 100.100.100.100
  '';

  system.activationScripts.postActivation.text = lib.mkAfter ''
    if [ -x ${tailscale} ]; then
      ${tailscale} set --ssh 2>/dev/null || echo "tailscale: daemon not reachable, Tailscale SSH not set" >&2
    fi
  '';
}
