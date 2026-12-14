{
  config,
  lib,
  pkgs,
  username,
  utils,
  ...
}:
let
  emulationRoot = "/run/media/deck/SD Card 512GB/Emulation";
  home = config.users.users.${username}.home;
  launchersPath = "/run/current-system/sw/share/emulation/launchers";
  packages = import ./packages.nix { inherit pkgs; };

  settings = format: target: source: {
    inherit format source;
    target = "${home}/${target}";
  };

  spec = (pkgs.formats.json { }).generate "emulation.json" {
    substitutions = {
      inherit home;
      emulation = emulationRoot;
    };
    files = [
      (settings "sections" ".config/PCSX2/inis/PCSX2.ini" ./config/pcsx2.ini)
      (settings "sections" ".config/mgba/config.ini" ./config/mgba.ini)
      (settings "sections" ".config/melonDS/melonDS.toml" ./config/melonds.toml)
      (settings "sections" ".config/eden/qt-config.ini" ./config/eden.ini)
      (settings "sections" ".config/ppsspp/PSP/SYSTEM/ppsspp.ini" ./config/ppsspp.ini)
      (settings "sections" ".config/ppsspp/PSP/SYSTEM/controls.ini" ./config/ppsspp-controls.ini)
      (settings "yaml" ".config/rpcs3/config.yml" ./config/rpcs3.yml)
      (settings "yaml" ".config/rpcs3/vfs.yml" ./config/rpcs3-vfs.yml)
      (settings "yaml" ".config/rpcs3/input_configs/global/Default.yml" ./config/rpcs3-input.yml)
      (settings "esde" "ES-DE/settings/es_settings.xml" ./config/es-de-settings.json)
      (settings "replace" ".config/steam-rom-manager/userData/userConfigurations.json" ./config/srm-parsers.json)
      (settings "json" ".config/steam-rom-manager/userData/userSettings.json" ./config/srm-settings.json)
    ];
    directories = [
      "saves/melonds/saves"
      "saves/melonds/states"
      "saves/mgba/saves"
      "saves/mgba/states"
      "saves/pcsx2/saves"
      "saves/pcsx2/states"
      "saves/retroarch/saves"
      "saves/retroarch/states"
      "storage/mgba/cheats"
      "storage/mgba/patches"
      "storage/mgba/screenshots"
      "storage/retroarch/cheats"
    ];
    links = {
      "${home}/.local/share/eden" = "${emulationRoot}/storage/eden";
      "tools/launchers" = launchersPath;
      "saves/ppsspp/saves" = "${home}/.config/ppsspp/PSP/SAVEDATA";
      "saves/ppsspp/states" = "${home}/.config/ppsspp/PSP/PPSSPP_STATE";
    }
    // lib.genAttrs' [
      "duckstation"
      "eden"
      "melonds"
      "mgba"
      "pcsx2-qt"
      "ppsspp"
      "retroarch"
      "rpcs3"
      "shadps4"
    ] (name: lib.nameValuePair "roms/emulators/${name}.sh" "${launchersPath}/${name}.sh");
  };

  applyConfig = "${pkgs.python3.withPackages (p: [ p.pyyaml ])}/bin/python3 ${./apply-config.py} ${spec}";
  sdCardMount = "${utils.escapeSystemdPath (dirOf emulationRoot)}.mount";

  retroarchOverrides = pkgs.runCommandLocal "retroarch-overrides" { } ''
    cp -r ${./config/retroarch} $out
    chmod -R u+w $out
    find $out -type f -exec sed -i \
      -e 's|@shaders@|${pkgs.libretro-shaders-slang}/share/libretro/shaders/shaders_slang|g' \
      -e 's|@filters@|${packages.retroarchVideoFilters}|g' \
      {} +
  '';
in
{
  environment.systemPackages = with packages; [
    eden
    es-de
    launchers
    melonds
    mgba
    pcsx2
    ppsspp
    retroarch
    rpcs3
    shadps4
    shadps4-qtlauncher
    steam-rom-manager
  ];
  environment.pathsToLink = [ "/share/emulation" ];

  systemd.services.emulation-links = {
    description = "Link the emulator launchers on the SD card";
    wantedBy = [ sdCardMount ];
    after = [ sdCardMount ];
    serviceConfig = {
      Type = "oneshot";
      User = username;
      ExecStart = "${applyConfig} --links-only";
    };
  };

  home-manager.users.${username} =
    { lib, ... }:
    {
      home.file = {
        "ES-DE/themes/epic-noir-revisited-es-de".source = packages.esdeTheme;
        "ES-DE/custom_systems/es_find_rules.xml".source = pkgs.replaceVars ./config/es-de-find-rules.xml {
          launchers = launchersPath;
          cores = "${packages.retroarch}/lib/retroarch/cores";
        };
        "ES-DE/custom_systems/es_systems.xml".source = ./config/es-de-systems.xml;
      };

      xdg.configFile."retroarch/config" = {
        source = retroarchOverrides;
        recursive = true;
      };

      home.activation.emulation = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${applyConfig}
      '';
    };
}
