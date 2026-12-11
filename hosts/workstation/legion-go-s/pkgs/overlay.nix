final: prev: {
  steamosPackages = final.lib.makeScope final.newScope (self: {
    linux = self.callPackage ./linux {
      kernelPatches = [
        final.kernelPatches.bridge_stp_helper
        final.kernelPatches.request_key_helper
      ];
    };
    linuxPackages = final.linuxPackagesFor self.linux;

    galileo-mura = self.callPackage ./galileo-mura { };
    jupiter-hw-support = self.callPackage ./jupiter-hw-support { };
    steamdeck-firmware = self.callPackage ./jupiter-hw-support/firmware.nix { };
    jupiter-dock-updater-bin = self.callPackage ./jupiter-dock-updater-bin { };

    cecd = self.callPackage ./cecd { };
    inputattach-cec-units = self.callPackage ./inputattach-cec-units { };

    gamescope = import ./gamescope {
      gamescope' = prev.gamescope;
      inherit (final) fetchFromGitHub;
    };
    gamescope-wsi = self.gamescope.override {
      enableExecutable = false;
      enableWsi = true;
    };

    mangohud = import ./mangohud {
      mangohud' = prev.mangohud;
      inherit (final) fetchpatch;
    };

    gamescope-session = self.callPackage ./gamescope-session { };

    xdg-desktop-portal-gamescope = self.callPackage ./xdg-desktop-portal-gamescope { };
    xdg-desktop-portal-holo = self.callPackage ./xdg-desktop-portal-holo { };
    steam_notif_daemon = self.callPackage ./steam_notif_daemon { };

    steamos-manager = self.callPackage ./steamos-manager { };
    vpower = self.callPackage ./vpower { };

    powerbuttond = self.callPackage ./powerbuttond { };
    inputplumber = self.callPackage ./inputplumber {
      inputplumber' = prev.inputplumber;
    };

    steamdeck-hw-theme = self.callPackage ./jupiter-hw-support/theme.nix { };
    holo-polkit-helpers = self.callPackage ./jupiter-hw-support/polkit-helpers.nix { };

    holo-session-selection = self.callPackage ./holo-session-selection/default.nix { };

    jovian-stubs = self.callPackage ./jovian-stubs { };
    jovian-steam-protocol-handler = self.callPackage ./jovian-steam-protocol-handler { };

    steam-unwrapped = self.callPackage ./steam/unwrapped.nix {
      steam-unwrapped' = prev.steam-unwrapped;
    };
    steam = self.callPackage ./steam/fhsenv.nix {
      steam' = prev.steam;
    };
    steam-run = self.steam.run;

    dmemcg-booster = self.callPackage ./dmemcg-booster { };

    decky-loader = self.callPackage ./decky-loader/stable.nix { };
    decky-loader-prerelease =
      let
        prerelease = self.callPackage ./decky-loader/prerelease.nix { };
        stable = self.decky-loader;
      in
      if final.lib.versionOlder prerelease.version stable.version then stable else prerelease;

    jovian-updater-logo-helper = self.callPackage ./jovian-updater-logo-helper { };
  });
}
