{
  config,
  enableLaravel,
  enableAggressiveTweaks ? false,
  lib,
  ...
}:
{
  homebrew = {
    enable = true;
    taps = builtins.attrNames config.nix-homebrew.taps;
    onActivation = {
      autoUpdate = true;
      cleanup = if enableAggressiveTweaks then "zap" else "none";
    };

    brews = [
      "xcodegen"
    ]
    ++ lib.optionals (config.networking.hostName != "macbook-mrscraper") [
      "swiftlint"
    ]
    ++ [
      "tailscale"
    ]
    ++ lib.optionals enableLaravel [
      "mysql"
      "postgresql@16"
      "redis"
    ];

    casks =
      lib.optionals (config.networking.hostName != "macbook-mrscraper") [
        "chromium"
      ]
      ++ [
        "helium-browser"
        "slack"
        "figma"
        "pritunl"
        "postman"
        "microsoft-teams"
        "obs"
        "protonvpn"
        "proton-pass"
        "proton-drive"
        "herdr-app"
      ]
      # No Discord on the mac mini.
      ++ lib.optionals (config.networking.hostName != "macmini-mrscraper") [
        "discord"
      ];
  };
}
