{
  pkgs,
  lib,
  enableRust ? false,
  enableVolta ? false,
  enableGolang ? false,
  ...
}:
{
  home.packages = with pkgs;
    [
      ripgrep
      fd
      fzf
      eza
      bat
      htop
      jq
      tree
      bun
      nodejs_22
      ffmpeg
      cmake
      ninja
      meson
      pkg-config
      ccache
      (
        if stdenv.hostPlatform.isDarwin then
          bear.overrideAttrs (old: {
            doCheck = false;
            postInstall =
              builtins.replaceStrings [ "libexec.so" ] [ "libexec${stdenv.hostPlatform.extensions.sharedLibrary}" ]
                old.postInstall;
          })
        else
          bear
      )
      android-tools
      protobuf
      awscli2
      kubectl
      k6
      uv
      grpcurl
      cargo-zigbuild
      nasm
      tree-sitter
      go
      nixfmt
      opencode
      google-cloud-sdk
      age
      sops
      gnupg
      gnumake
      wireguard-tools
      nmap
      screen
      picocom
      minicom
      esptool
      espflash
      probe-rs-tools
      openocd
      cargo-generate
      ldproxy
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      xcodes
      duti
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      wl-clipboard
      xclip
      lsb-release
      usbutils
      libgpiod
    ]
    ++ lib.optionals enableRust [ rustup ]
    ++ lib.optionals enableVolta [ volta ]
    ++ lib.optionals enableGolang [ gopls ];

  home.sessionVariables =
    {
      DISABLE_AUTOUPDATER = "1";
      NPM_CONFIG_PREFIX = "$HOME/.npm-global";
      DB_SQLITE_POOL_SIZE = "4";
      N8N_RUNNERS_ENABLED = "true";
      N8N_BLOCK_ENV_ACCESS_IN_NODE = "false";
      N8N_GIT_NODE_DISABLE_BARE_REPOS = "true";
      N8N_CUSTOM_EXTENSIONS = "$HOME/Development/mrscraper/n8n-nodes-mrscraper";
    }
    // lib.optionalAttrs enableRust {
      RUSTUP_HOME = "$HOME/.rustup";
      CARGO_HOME = "$HOME/.cargo";
    }
    // lib.optionalAttrs enableVolta {
      VOLTA_HOME = "$HOME/.volta";
    }
    // lib.optionalAttrs enableGolang {
      GOPATH = "$HOME/go";
      GOBIN = "$HOME/go/bin";
    };

  home.sessionPath =
    [
      "$HOME/.local/bin"
      "$HOME/go/bin"
      "$HOME/.bun/bin"
      "$HOME/.npm-global/bin"
    ]
    ++ lib.optionals enableRust [ "$HOME/.cargo/bin" ]
    ++ lib.optionals enableVolta [ "$HOME/.volta/bin" ];
}
