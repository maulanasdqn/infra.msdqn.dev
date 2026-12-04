{ config, ... }:
let
  accessLogs = "${config.services.caddy.logDir}/access-*.log";

  caddyJail = settings: {
    settings = {
      enabled = true;
      backend = "auto";
      logpath = accessLogs;
      action = "%(banaction_allports)s";
      protocol = "all";
    }
    // settings;
  };
in
{
  services.caddy.enable = true;

  services.fail2ban.jails = {
    caddy-auth = caddyJail {
      filter = "caddy-auth";
      maxretry = 5;
      findtime = "10m";
      bantime = "1h";
    };

    caddy-bad-request = caddyJail {
      filter = "caddy-bad-request";
      maxretry = 20;
      findtime = "1m";
      bantime = "30m";
    };

    caddy-scan = caddyJail {
      filter = "caddy-scan";
      maxretry = 100;
      findtime = "1m";
      bantime = "30m";
    };
  };

  environment.etc = {
    "fail2ban/filter.d/caddy-common.conf".text = ''
      [Definition]
      _caddy_prefix = ^\{"level":"[a-z]+",[^{]*"logger":"http\.log\.access[^"]*","msg":"handled request","request":\{"remote_ip":"[^"]*","remote_port":"[^"]*","client_ip":"<HOST>",
    '';
    "fail2ban/filter.d/caddy-auth.conf".text = ''
      [INCLUDES]
      before = caddy-common.conf

      [Definition]
      failregex = %(_caddy_prefix)s"proto":"[^"]*","method":"POST","host":"[^"]*","uri":"/auth/password-login[?"].*"status":401,
      ignoreregex =
      datepattern = "ts":{EPOCH}
    '';
    "fail2ban/filter.d/caddy-bad-request.conf".text = ''
      [INCLUDES]
      before = caddy-common.conf

      [Definition]
      failregex = %(_caddy_prefix)s.*"status":400,
      ignoreregex =
      datepattern = "ts":{EPOCH}
    '';
    "fail2ban/filter.d/caddy-scan.conf".text = ''
      [INCLUDES]
      before = caddy-common.conf

      [Definition]
      failregex = %(_caddy_prefix)s"proto":"[^"]*","method":"[A-Z]+","host":"[^"]*","uri":"(?![^"]*\.(?:jpg|jpeg|png|gif|ico|css|js|woff|woff2|svg)[?"])[^"]*".*"status":(?:401|403|404),
      ignoreregex =
      datepattern = "ts":{EPOCH}
    '';
  };
}
