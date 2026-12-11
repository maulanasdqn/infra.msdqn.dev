{ pkgs, ... }:
{
  boot.initrd.kernelModules = [
    "amdgpu"
  ];
  hardware.enableRedistributableFirmware = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chmod a+w /sys/class/backlight/%k/brightness"
  '';
}
