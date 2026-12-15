{
  config,
  lib,
  pkgs,
  username,
  enableTilingWM,
  ...
}:
{
  imports = [
    ./desktop.nix
    ../modules/nixos/android.nix
    ../modules/nixos/performance.nix
  ];

  users.users.${username}.extraGroups = [
    "wheel"
    "networkmanager"
    "docker"
    "audio"
    "video"
  ];

  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
  };

  services.libinput = {
    enable = true;
    touchpad = {
      naturalScrolling = true;
      tapping = true;
    };
  };

  services.displayManager.regreet = lib.mkIf enableTilingWM {
    enable = true;

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "rose-pine";
      package = pkgs.rose-pine-icon-theme;
    };
    cursorTheme = {
      name = "macOS";
      package = pkgs.apple-cursor;
    };
    font = {
      name = "Quicksand";
      package = pkgs.quicksand;
      size = 12;
    };

    settings = {
      appearance.greeting_msg = "Welcome back";
      commands = {
        reboot = [
          "systemctl"
          "reboot"
        ];
        poweroff = [
          "systemctl"
          "poweroff"
        ];
      };
    };

    extraCss = ''
      window {
        background-color: #000000;
      }

      #main-box {
        background-color: rgba(31, 29, 46, 0.88);
        border: 1px solid rgba(196, 167, 231, 0.35);
        border-radius: 16px;
        padding: 28px;
      }

      button, entry {
        border-radius: 10px;
      }
    '';
  };

  services.greetd.settings.initial_session = lib.mkIf enableTilingWM {
    command = "${config.programs.hyprland.package}/bin/Hyprland";
    user = username;
  };

  systemd.services.greetd.environment.XDG_DATA_DIRS = lib.mkIf enableTilingWM (
    lib.concatStringsSep ":" [
      "${config.services.displayManager.sessionData.desktops}/share"
      "/run/current-system/sw/share"
    ]
  );

  services.displayManager.defaultSession = lib.mkIf enableTilingWM "hyprland";

  programs.hyprland = lib.mkIf enableTilingWM {
    enable = true;
    xwayland.enable = true;
  };

  xdg.portal = lib.mkIf enableTilingWM {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
    ];
    config = {
      common = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
      };
    };
  };

  programs.dconf.enable = true;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
    jack.enable = true;

    extraLadspaPackages = [ pkgs.rnnoise-plugin ];

    extraConfig.pipewire."99-input-denoising" = {
      "context.modules" = [
        {
          name = "libpipewire-module-filter-chain";
          args = {
            "node.description" = "Noise Canceling Source";
            "media.name" = "Noise Canceling Source";
            "filter.graph" = {
              nodes = [
                {
                  type = "ladspa";
                  name = "rnnoise";
                  plugin = "librnnoise_ladspa";
                  label = "noise_suppressor_mono";
                  control = {
                    "VAD Threshold (%)" = 50.0;
                    "VAD Grace Period (ms)" = 200;
                    "Retroactive VAD Grace (ms)" = 0;
                  };
                }
              ];
            };
            "capture.props" = {
              "node.name" = "capture.rnnoise_source";
              "node.passive" = true;
              "audio.rate" = 48000;
            };
            "playback.props" = {
              "node.name" = "rnnoise_source";
              "media.class" = "Audio/Source";
              "audio.rate" = 48000;
            };
          };
        }
      ];
    };
  };

  programs = {
    git = {
      enable = true;
      lfs.enable = true;
    };
    gnupg.agent.enable = true;
    # OpenSSH's agent, not gpg-agent: gpg-agent asks for a new passphrase in a
    # pinentry dialog for every key AddKeysToAgent hands it, which stalls git.
    ssh.startAgent = true;
  };

  services.printing.enable = true;

  services.logind.settings.Login = {
    HandleLidSwitch = "hibernate";
    HandleLidSwitchExternalPower = "hibernate";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };

  services.udev.packages = lib.optionals enableTilingWM [ pkgs.swayosd ];

  security.polkit.enable = true;

  programs.hyprlock.enable = enableTilingWM;

  systemd.packages = [ pkgs.pritunl-client ];
  systemd.services.pritunl-client.wantedBy = [ "multi-user.target" ];

  environment.systemPackages =
    with pkgs;
    [
      wget
      curl
      unzip
      zip
      htop
      btop
      fastfetch
      gcc
      gnumake
      cmake
      libnotify
      pritunl-client
      wireguard-tools
    ]
    ++ lib.optionals enableTilingWM [
      nautilus
      polkit_gnome
      swaybg
      swayosd
      brightnessctl
      hyprlock
      hypridle
      hyprpicker
      grim
      slurp
      wl-clipboard
      cliphist
      mako
    ];
}
