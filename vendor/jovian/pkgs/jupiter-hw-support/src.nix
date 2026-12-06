{
  stdenv,
  fetchFromGitHub,
  replaceVars,
  jovian-steam-protocol-handler,
  systemd,
}:

stdenv.mkDerivation rec {
  pname = "jupiter-hw-support-source";
  version = "20260930.1";

  src = fetchFromGitHub {
    owner = "Jovian-Experiments";
    repo = "jupiter-hw-support";
    rev = "jupiter-${version}";
    hash = "sha256-sHcUDZjxfDT6OgyFCfOMoSX00ji5FJVf4oxq4PAuL6s=";
  };

  patches = [
    (replaceVars ./automount-fix-system-paths.patch {
      handler = jovian-steam-protocol-handler;
      systemd = systemd;
    })
    ./0001-Jovian-Ensure-automounting-works-for-any-UID-1000-us.patch
    ./0001-steamos-automount-Harden-against-missing-run-media.patch
    ./0001-format-device-Harden-against-mountpoint-being-listed.patch
  ];

  dontCheckForBrokenSymlinks = true;

  installPhase = ''
    cp -r . $out
  '';
}
