{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  libxcb,
  libxkbcommon,
  libGL,
  vulkan-loader,
  wayland,
}:
let
  appVersion = "0.1.20";
  coreVersion = "0.1.23";

  app = fetchurl {
    url = "https://releases.herdr.dev/app/${appVersion}/herdr-app-linux-x86_64.tar.gz";
    sha256 = "d52ba97b72b319e0457bccf97489cbea5b636fdbfbf8e50732fb7d17c2bcd2d4";
  };

  core = fetchurl {
    url = "https://releases.herdr.dev/core/${coreVersion}/herdr-core-linux-x86_64.tar.gz";
    sha256 = "c2779a183d8dae5183e08a3492b7fcb24e95d5da26386428365a884a9c02066d";
  };

  runtimeLibs = [
    libxcb
    libxkbcommon
    libGL
    vulkan-loader
    wayland
  ];
in
stdenv.mkDerivation {
  pname = "herdr-app";
  version = appVersion;

  srcs = [
    app
    core
  ];
  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    libxcb
    libxkbcommon
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 herdr-app/herdr-app $out/libexec/herdr-app/herdr-app
    install -Dm755 herdr-core $out/bin/herdr-core
    ln -s herdr-core $out/bin/hc
    install -Dm644 herdr-app/herdr-app.svg $out/share/icons/hicolor/scalable/apps/herdr-app.svg

    makeWrapper $out/libexec/herdr-app/herdr-app $out/bin/herdr-app \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
      --prefix PATH : $out/bin

    mkdir -p $out/share/applications
    cat > $out/share/applications/herdr-app.desktop <<DESKTOP
    [Desktop Entry]
    Type=Application
    Name=Herdr
    Comment=Terminals and coding agents that keep running
    Exec=$out/bin/herdr-app
    Icon=herdr-app
    Terminal=false
    Categories=Development;
    StartupWMClass=herdr-app
    DESKTOP

    runHook postInstall
  '';

  meta = {
    description = "Herdr desktop app for terminals and coding agents, with herdr-core";
    homepage = "https://herdr.dev";
    platforms = [ "x86_64-linux" ];
    mainProgram = "herdr-app";
  };
}
