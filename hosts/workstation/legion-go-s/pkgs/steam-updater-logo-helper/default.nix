{
  writeShellApplication,
  lib,
  drm_info,
  imagemagick,

}:

writeShellApplication {
  name = "steam-updater-logo-helper";

  runtimeInputs = [
    drm_info
    imagemagick
  ];

  text = builtins.readFile ./steam-updater-logo-helper.sh;

  meta = {
    license = lib.licenses.mit;
  };
}
