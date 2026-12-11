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
      "postgresql@17"
      "php@8.3"
      "gstreamer"
      "minio-mc"
      "apktool"
      "jadx"
      "llama.cpp"
      "maven"
      "poppler"
      "python@3.12"
      "shaderc"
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
        "microsoft-edge"
        "android-studio"
        "raspberry-pi-imager"
        "discord"
        "kitty"
        "mitmproxy"
      ];
  };
}
