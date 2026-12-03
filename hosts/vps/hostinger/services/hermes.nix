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

  services.nginx.virtualHosts."hermes.randika.dev" = {
    enableACME = true;
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:9119";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
        proxy_cache off;
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
      '';
    };
  };
}
