final: prev: {
  jovianPackages = final.lib.makeScope final.newScope (self: {
    linux = self.callPackage ./pkgs/linux {
      kernelPatches = [
        final.kernelPatches.bridge_stp_helper
        final.kernelPatches.request_key_helper
      ];
    };
    linuxPackages = final.linuxPackagesFor self.linux;
    linux-firmware-holo = self.callPackage ./pkgs/linux-firmware-holo { };

    mesa-radeonsi = self.callPackage ./pkgs/mesa-radeonsi { };
    mesa-radv = self.callPackage ./pkgs/mesa-radv { };

    jupiter-fan-control = self.callPackage ./pkgs/jupiter-fan-control { };
    galileo-mura = self.callPackage ./pkgs/galileo-mura { };
    jupiter-hw-support = self.callPackage ./pkgs/jupiter-hw-support { };
    steamdeck-firmware = self.callPackage ./pkgs/jupiter-hw-support/firmware.nix { };
    steamdeck-bios-fwupd = self.callPackage ./pkgs/jupiter-hw-support/bios-fwupd.nix { };
    jupiter-dock-updater-bin = self.callPackage ./pkgs/jupiter-dock-updater-bin { };

    cecd = self.callPackage ./pkgs/cecd { };
    inputattach-cec-units = self.callPackage ./pkgs/inputattach-cec-units { };

    steamdeck-dsp = self.callPackage ./pkgs/steamdeck-dsp { };
    noisetorch-ladspa = self.callPackage ./pkgs/noisetorch-ladspa { };
    pipewire = self.callPackage ./pkgs/pipewire {
      pipewire' = prev.pipewire;
    };
    wireplumber = self.callPackage ./pkgs/wireplumber {
      wireplumber' = prev.wireplumber;
    };

    gamescope = import ./pkgs/gamescope {
      gamescope' = prev.gamescope;
      inherit (final) fetchFromGitHub;
    };
    gamescope-wsi = self.gamescope.override {
      enableExecutable = false;
      enableWsi = true;
    };

    mangohud = import ./pkgs/mangohud {
      mangohud' = prev.mangohud;
      inherit (final) fetchpatch;
    };

    gamescope-session = self.callPackage ./pkgs/gamescope-session { };

    xdg-desktop-portal-gamescope = self.callPackage ./pkgs/xdg-desktop-portal-gamescope { };
    xdg-desktop-portal-holo = self.callPackage ./pkgs/xdg-desktop-portal-holo { };
    steam_notif_daemon = self.callPackage ./pkgs/steam_notif_daemon { };

    steamos-manager = self.callPackage ./pkgs/steamos-manager { };
    vpower = self.callPackage ./pkgs/vpower { };

    powerbuttond = self.callPackage ./pkgs/powerbuttond { };
    inputplumber = self.callPackage ./pkgs/inputplumber {
      inputplumber' = prev.inputplumber;
    };

    steamdeck-hw-theme = self.callPackage ./pkgs/jupiter-hw-support/theme.nix { };
    holo-polkit-helpers = self.callPackage ./pkgs/jupiter-hw-support/polkit-helpers.nix { };

    holo-session-selection = self.callPackage ./pkgs/holo-session-selection/default.nix { };

    jovian-stubs = self.callPackage ./pkgs/jovian-stubs { };
    jovian-steam-protocol-handler = self.callPackage ./pkgs/jovian-steam-protocol-handler { };

    steam-unwrapped = self.callPackage ./pkgs/steam/unwrapped.nix {
      steam-unwrapped' = prev.steam-unwrapped;
    };
    steam = self.callPackage ./pkgs/steam/fhsenv.nix {
      steam' = prev.steam;
    };
    steam-run = self.steam.run;

    dmemcg-booster = self.callPackage ./pkgs/dmemcg-booster { };
    kcgroups = self.callPackage ./pkgs/kcgroups { };
    plasma-foreground-booster = self.callPackage ./pkgs/plasma-foreground-booster { };

    sdgyrodsu = self.callPackage ./pkgs/sdgyrodsu { };

    decky-loader = self.callPackage ./pkgs/decky-loader/stable.nix { };
    decky-loader-prerelease =
      let
        prerelease = self.callPackage ./pkgs/decky-loader/prerelease.nix { };
        stable = self.decky-loader;
      in
      if final.lib.versionOlder prerelease.version stable.version then stable else prerelease;

    jovian-hardware-survey = self.callPackage ./pkgs/jovian-hardware-survey { };
    jovian-updater-logo-helper = self.callPackage ./pkgs/jovian-updater-logo-helper { };
  });
}
