{ lib, ... }:
{
  virtualisation.docker.enableOnBoot = lib.mkForce false;

  systemd.services.pritunl-client.wantedBy = lib.mkForce [ ];

  networking.modemmanager.enable = lib.mkForce false;
  services.fwupd.enable = lib.mkForce false;
  services.geoclue2.enable = lib.mkForce false;

  systemd.user.services = lib.genAttrs [
    "kde-baloo"
    "kde-baloo-idle-monitor"
    "akonadi_control"
    "kunifiedpush-distributor"
    "app-org.kde.discover.notifier@autostart"
  ] (_: { enable = false; });
}
