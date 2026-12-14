{ pkgs }:
let
  inherit (pkgs) lib;

  appImage =
    {
      pname,
      version,
      src,
      desktopName,
      contents ? pkgs.appimageTools.extract { inherit pname version src; },
      categories ? [
        "Game"
        "Emulator"
      ],
    }:
    pkgs.symlinkJoin {
      name = "${pname}-${version}";
      nativeBuildInputs = [ pkgs.makeWrapper ];
      paths = [
        (pkgs.appimageTools.wrapAppImage {
          inherit pname version;
          src = contents;
        })
        (pkgs.makeDesktopItem {
          name = pname;
          inherit desktopName categories;
          exec = "${pname} %f";
        })
      ];
      postBuild = ''
        mkdir -p $out/share/${pname}
        ln -s ${src} $out/share/${pname}/source
        wrapProgram $out/bin/${pname} \
          --unset QT_PLUGIN_PATH \
          --unset QML2_IMPORT_PATH \
          --unset NIXPKGS_QT6_QML_IMPORT_PATH
      '';
      meta.mainProgram = pname;
    };
in
rec {
  pcsx2 = appImage {
    pname = "pcsx2-qt";
    version = "2.9.217";
    desktopName = "PCSX2";
    src = pkgs.fetchurl {
      url = "https://github.com/PCSX2/pcsx2/releases/download/v2.9.217/pcsx2-v2.9.217-linux-appimage-x64-Qt.AppImage";
      hash = "sha256-Okr/M07v6v2LLRDGREhBXqSeJ6hR9bsyY5YBvnBiiak=";
    };
  };

  rpcs3 =
    let
      version = "0.0.43-20376";
      src = pkgs.fetchurl {
        url = "https://github.com/RPCS3/rpcs3-binaries-linux/releases/download/build-1f2e2eb953eb87c548f317b16c68850ab9e4b9e1/rpcs3-v0.0.43-20376-1f2e2eb9_linux64.AppImage";
        hash = "sha256-yK3XdU2TZ4IsFSKCp7pV6U8pZvH7I9P+SdFzgTfuXJw=";
      };
    in
    appImage {
      pname = "rpcs3";
      desktopName = "RPCS3";
      inherit version src;
      contents = pkgs.runCommandLocal "rpcs3-${version}-extracted" { } ''
        mkdir $out
        ${pkgs.dwarfs}/bin/dwarfsextract -i ${src} -O auto -o $out
      '';
    };

  retroarchVideoFilters = pkgs.stdenv.mkDerivation {
    pname = "retroarch-video-filters";
    inherit (pkgs.retroarch-bare) version src;
    sourceRoot = "${pkgs.retroarch-bare.src.name}/gfx/video_filters";
    dontConfigure = true;
    makeFlags = [ "compiler=cc" ];
    installPhase = ''
      mkdir -p $out/video
      cp *.so *.filt $out/video
    '';
  };

  retroarch = pkgs.retroarch-bare.wrapper {
    cores = lib.attrVals [
      "beetle-lynx"
      "beetle-ngp"
      "beetle-pce"
      "beetle-pce-fast"
      "beetle-pcfx"
      "beetle-psx-hw"
      "beetle-saturn"
      "beetle-vb"
      "beetle-wswan"
      "bsnes-hd"
      "dosbox-pure"
      "fbneo"
      "flycast"
      "gambatte"
      "gearsystem"
      "genesis-plus-gx"
      "handy"
      "melondsds"
      "mesen"
      "mgba"
      "mupen64plus"
      "neocd"
      "nestopia"
      "opera"
      "picodrive"
      "puae"
      "sameboy"
      "snes9x"
      "stella"
      "swanstation"
      "vice-x64sc"
      "virtualjaguar"
    ] pkgs.libretro;
    settings = {
      assets_directory = "${pkgs.retroarch-assets}/share/retroarch/assets";
      joypad_autoconfig_dir = "${pkgs.retroarch-joypad-autoconfig}/share/libretro/autoconfig";
      libretro_info_path = "${pkgs.libretro-core-info}/share/retroarch/cores";
      video_shader_dir = "${pkgs.libretro-shaders-slang}/share/libretro/shaders/shaders_slang";
      config_save_on_exit = "false";
    }
    // lib.importJSON ./config/retroarch.json;
  };

  inherit (pkgs)
    eden
    es-de
    melonds
    mgba
    shadps4
    shadps4-qtlauncher
    steam-rom-manager
    ;
  ppsspp = pkgs.ppsspp-sdl;

  launchers =
    let
      launcher = path: command: {
        name = "share/emulation/launchers/${path}.sh";
        path = pkgs.writeShellScript "${baseNameOf path}.sh" ''
          unset LD_LIBRARY_PATH
          args=()
          for arg in "$@"; do
            arg="''${arg#\'}"
            args+=("''${arg%\'}")
          done
          set -- "''${args[@]}"
          ${command}
        '';
      };
      run = program: ''exec ${program} "$@"'';
    in
    pkgs.linkFarm "emulation-launchers" [
      (launcher "pcsx2-qt" (run (lib.getExe pcsx2)))
      (launcher "duckstation" ''
        args=()
        for arg in "$@"; do
          case "$arg" in
            -*) ;;
            *) args+=("$arg") ;;
          esac
        done
        if [ ''${#args[@]} -gt 0 ]; then
          set -- -f -L ${retroarch}/lib/retroarch/cores/mednafen_psx_hw_libretro.so "''${args[@]}"
        else
          set --
        fi
        exec ${lib.getExe retroarch} "$@"
      '')
      (launcher "eden" (run "${pkgs.gamemode}/bin/gamemoderun ${eden}/bin/eden"))
      (launcher "ryujinx" ''
        if [ "''${1-}" = --fullscreen ]; then
          shift
        fi
        if [ $# -gt 0 ]; then
          set -- -f -g "$1"
        fi
        exec ${pkgs.gamemode}/bin/gamemoderun ${eden}/bin/eden "$@"
      '')
      (launcher "mgba" (run "${mgba}/bin/mgba-qt"))
      (launcher "melonds" (run "${melonds}/bin/melonDS"))
      (launcher "ppsspp" (run (lib.getExe ppsspp)))
      (launcher "es-de/es-de" (run (lib.getExe es-de)))
      (launcher "esde/emulationstationde" (run (lib.getExe es-de)))
      (launcher "srm/steamrommanager" (run (lib.getExe steam-rom-manager)))
      (launcher "rpcs3" ''
        if [[ "''${1-}" == *.desktop ]]; then
          set -- --no-gui "$(${pkgs.gnugrep}/bin/grep -m1 '^Exec=' "$1" | ${pkgs.gnused}/bin/sed 's/%%/%/g; s/.*"\([^"]*\)"[^"]*$/\1/')"
        fi
        exec ${lib.getExe rpcs3} "$@"
      '')
      (launcher "shadps4" ''
        if [[ "''${1-}" == *.desktop ]]; then
          set -- -g "$(${pkgs.gnugrep}/bin/grep -m1 '^Exec=' "$1" | ${pkgs.gnused}/bin/sed 's/.*"\([^"]*\)"[^"]*$/\1/')"
        fi
        if [ $# -eq 0 ]; then
          exec ${lib.getExe shadps4-qtlauncher}
        fi
        exec ${lib.getExe shadps4} "$@"
      '')
      (launcher "retroarch" ''
        args=()
        while [ $# -gt 0 ]; do
          if [ "$1" = -L ] && [ $# -gt 1 ]; then
            args+=(-L "${retroarch}/lib/retroarch/cores/$(${pkgs.coreutils}/bin/basename "$2")")
            shift 2
          else
            args+=("$1")
            shift
          fi
        done
        exec ${lib.getExe retroarch} "''${args[@]}"
      '')
    ];

  esdeTheme = pkgs.fetchFromGitHub {
    owner = "anthonycaccese";
    repo = "epic-noir-revisited-es-de";
    rev = "0db85d77a8f4f47dbb5715d2d58493538c582dcf";
    hash = "sha256-pU/Z5xW/nuj62+27bV8CNVByGAOtgQHkd8H76RKRKR0=";
  };
}
