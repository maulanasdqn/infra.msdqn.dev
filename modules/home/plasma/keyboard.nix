{ lib, pkgs, ... }:
{
  home.activation.swapCapsEscape = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kxkbrc \
      --group Layout --key Options "caps:swapescape"
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kxkbrc \
      --group Layout --key ResetOldOptions --type bool true
    run ${pkgs.dbus}/bin/dbus-send --session --type=signal /Layouts org.kde.keyboard.reloadConfig || true
  '';
}
