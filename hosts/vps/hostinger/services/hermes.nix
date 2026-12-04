{ pkgs, ... }:
{
  services.hermes-agent = {
    enable = true;
    addToSystemPackages = true;
    extraPackages = [ pkgs.chromium ];
    environment.AGENT_BROWSER_EXECUTABLE_PATH = "${pkgs.chromium}/bin/chromium";
    environmentFiles = [ "/var/lib/hermes/env" ];
    backend.mode = "dashboard";
    settings = {
      model = {
        provider = "deepseek";
        default = "deepseek-flash";
      };
      terminal = {
        backend = "local";
        timeout = 180;
      };
      memory = {
        memory_enabled = true;
        user_profile_enabled = true;
      };
      compression = {
        threshold_tokens = 80000;
        protect_last_n = 20;
      };
      browser.snapshot_threshold = 4000;
      auxiliary.background_review.enabled = false;
    };
  };

  services.caddy.virtualHosts."hermes.randika.dev".extraConfig = ''
    reverse_proxy 127.0.0.1:9119 {
      flush_interval -1
      transport http {
        read_timeout 1h
        write_timeout 1h
      }
    }
  '';
}
