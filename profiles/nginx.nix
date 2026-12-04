{ pkgs, lib, ... }:
{
  services.nginx = {
    enable = true;
    additionalModules = [ pkgs.nginxModules.brotli ];
    recommendedGzipSettings = lib.mkForce false;
    recommendedOptimisation = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    clientMaxBodySize = "100m";
    recommendedBrotliSettings = lib.mkForce false;
    sslCiphers = "ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384";
    proxyTimeout = "300s";
    appendHttpConfig = ''
      ssl_ecdh_curve X25519:secp384r1:prime256v1;
      ssl_conf_command Groups X25519:secp384r1:prime256v1;
      proxy_headers_hash_max_size 1024;
      proxy_headers_hash_bucket_size 128;

      # ===== RATE LIMITING ZONES =====
      # General API rate limit: 10 requests/second per IP
      limit_req_zone $binary_remote_addr zone=api_limit:10m rate=10r/s;

      # Strict limit for auth endpoints: 5 requests/second
      limit_req_zone $binary_remote_addr zone=auth_limit:10m rate=5r/s;

      # Static assets: 50 requests/second (more permissive)
      limit_req_zone $binary_remote_addr zone=static_limit:10m rate=50r/s;

      # AI/LLM endpoints: 2 requests/second (expensive operations)
      limit_req_zone $binary_remote_addr zone=ai_limit:10m rate=2r/s;

      # Upload endpoints: 5 requests/minute
      limit_req_zone $binary_remote_addr zone=upload_limit:10m rate=5r/m;

      # Connection limits per IP
      limit_conn_zone $binary_remote_addr zone=conn_per_ip:10m;

      # ===== SECURITY SETTINGS =====
      # Note: server_tokens is already set by recommendedOptimisation
      # Note: client_max_body_size is set via services.nginx.clientMaxBodySize
      # Note: keepalive_timeout is set by recommendedOptimisation

      # Rate limit response codes
      limit_req_status 429;
      limit_conn_status 429;
    '';

    virtualHosts."_" = {
      default = true;
      locations."/" = {
        return = "200 'NixOS VPS is running!'";
        extraConfig = ''
          add_header Content-Type text/plain;
        '';
      };
    };
  };

  services.fail2ban = {
    jails = {

      nginx-http-auth = {
        settings = {
          enabled = true;
          port = "http,https";
          filter = "nginx-http-auth";
          maxretry = 3;
          bantime = "1h";
        };
      };

      nginx-botsearch = {
        settings = {
          enabled = true;
          port = "http,https";
          filter = "nginx-botsearch";
          maxretry = 5;
          bantime = "1h";
        };
      };

      nginx-limit-req = {
        settings = {
          enabled = true;
          port = "http,https";
          filter = "nginx-limit-req";
          maxretry = 10;
          findtime = "1m";
          bantime = "10m";
        };
      };

      nginx-bad-request = {
        settings = {
          enabled = true;
          port = "http,https";
          filter = "nginx-bad-request";
          maxretry = 20;
          findtime = "1m";
          bantime = "30m";
        };
      };

      nginx-req-limit = {
        settings = {
          enabled = true;
          port = "http,https";
          logpath = "/var/log/nginx/access.log";
          maxretry = 100;
          findtime = "1m";
          bantime = "30m";
        };
      };
    };
  };

  environment.etc = {
    "fail2ban/filter.d/nginx-bad-request.local".text = ''
      [Definition]
      failregex = ^<HOST> .* "(GET|POST|HEAD|PUT|DELETE|PATCH).*" 400
      ignoreregex =
    '';
    "fail2ban/filter.d/nginx-req-limit.local".text = ''
      [Definition]
      failregex = ^<HOST> .* "(GET|POST|HEAD|PUT|DELETE|PATCH).*" (403|404)
      ignoreregex = \.(jpg|jpeg|png|gif|ico|css|js|woff|woff2|svg)
    '';
  };
}
