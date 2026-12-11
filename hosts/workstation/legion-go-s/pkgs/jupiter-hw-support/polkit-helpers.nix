{
  stdenv,
  callPackage,
  resholve,
  bash,
  coreutils,
  dmidecode,
  gawk,
  gnugrep,
  steamos-stubs,
  jupiter-dock-updater-bin,
  jupiter-hw-support,
  libcap,
  steamdeck-firmware,
  systemd,
  wirelesstools,
}:

let
  src = callPackage ./src.nix { };

  solution = {
    scripts = [ "bin/holo-polkit-helpers/*" ];
    interpreter = "${bash}/bin/bash";
    inputs = [
      coreutils
      dmidecode
      gawk
      gnugrep
      "${jupiter-dock-updater-bin}/lib/jupiter-dock-updater"
      steamos-stubs
      jupiter-hw-support
      "${jupiter-hw-support}/lib/hwsupport"
      libcap
      steamdeck-firmware
      systemd
      wirelesstools
    ];
    execer = [
      "cannot:${dmidecode}/bin/dmidecode"
      "cannot:${steamos-stubs}/bin/holo-reboot"
      "cannot:${steamos-stubs}/bin/holo-factory-reset-config"
      "cannot:${steamos-stubs}/bin/holo-select-branch"
      "cannot:${steamos-stubs}/bin/holo-update"
      "cannot:${jupiter-dock-updater-bin}/lib/jupiter-dock-updater/jupiter-dock-updater.sh"
      "cannot:${jupiter-hw-support}/bin/jupiter-check-support"
      "cannot:${jupiter-hw-support}/lib/hwsupport/format-device.sh"
      "cannot:${jupiter-hw-support}/lib/hwsupport/format-sdcard.sh"
      "cannot:${jupiter-hw-support}/lib/hwsupport/trim-devices.sh"
      "cannot:${steamdeck-firmware}/bin/jupiter-biosupdate"
      "cannot:${systemd}/bin/poweroff"
      "cannot:${systemd}/bin/reboot"
      "cannot:${systemd}/bin/systemctl"
      "cannot:${systemd}/bin/systemd-cat"
    ];
    fake = {
      external = [ "pkexec" ];
    };
    fix = {
      "/usr/bin/jupiter-biosupdate" = true;
      "/usr/bin/jupiter-check-support" = true;
      "/usr/bin/holo-factory-reset-config" = true;
      "/usr/bin/holo-reboot" = true;
      "/usr/bin/holo-select-branch" = true;
      "/usr/bin/holo-update" = true;
      "/usr/lib/hwsupport/format-device.sh" = true;
      "/usr/lib/hwsupport/format-sdcard.sh" = true;
      "/usr/lib/hwsupport/trim-devices.sh" = true;
      "/usr/lib/jupiter-dock-updater/jupiter-dock-updater.sh" = true;
    };
    keep = {
      "/usr/lib/hwsupport/jupiter-amp-control" = true;
    };
  };
in
stdenv.mkDerivation {
  pname = "holo-polkit-helpers";

  inherit src;
  inherit (src) version;

  patchPhase = ''
    runHook prePatch

    substituteInPlace usr/share/polkit-1/actions/org.valve.holo.policy --replace-fail /usr $out

    runHook postPatch
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,share}
    cp -r usr/bin/holo-polkit-helpers $out/bin/holo-polkit-helpers
    cp -r usr/share/polkit-1 $out/share

    ${resholve.phraseSolution "holo-polkit-helpers" solution}
    runHook postInstall
  '';
}
