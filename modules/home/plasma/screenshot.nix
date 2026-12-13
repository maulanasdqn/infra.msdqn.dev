{ lib, pkgs, ... }:
{
  xdg.desktopEntries.screenshot-region = {
    name = "Screenshot Region to Clipboard";
    exec = "spectacle --region --background --copy-image --nonotify";
    icon = "spectacle";
    noDisplay = true;
    settings."X-KDE-Shortcuts" = "Meta+Shift+4";
  };

  home.activation.screenshotRegionShortcut = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file kglobalshortcutsrc \
      --group services --group screenshot-region.desktop \
      --key _launch "Meta+Shift+4"
  '';
}
