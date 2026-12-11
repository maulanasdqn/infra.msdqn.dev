{ lib, pkgs, ... }:

let
  inherit (lib) mkDefault;
  steamos = pkgs.steamosPackages;
in
{
  boot.kernelParams = [
    "log_buf_len=4M"
    "amd_iommu=off"
    "amdgpu.lockup_timeout=5000,10000,10000,5000"
    "ttm.pages_min=2097152"
    "amdgpu.sched_hw_submission=4"
    "amdgpu.dcdebugmask=0x60000"
    "audit=0"
  ];

  boot.kernel.sysctl = {
    "kernel.sched_cfs_bandwidth_slice_us" = mkDefault 3000;
    "kernel.split_lock_mitigate" = mkDefault 0;
    "net.ipv4.tcp_fin_timeout" = mkDefault 5;
    "net.ipv4.tcp_mtu_probing" = mkDefault 1;
    "vm.max_map_count" = lib.mkOverride 999 2147483642;
  };

  systemd.tmpfiles.settings."10-steamos-mm" = {
    "/sys/kernel/mm/transparent_hugepage/enabled".w.argument = mkDefault "always";
    "/sys/kernel/mm/transparent_hugepage/defrag".w.argument = mkDefault "madvise";
    "/sys/kernel/mm/transparent_hugepage/shmem_enabled".w.argument = mkDefault "advise";
    "/sys/kernel/mm/lru_gen/enabled".w.argument = mkDefault "y";
  };

  systemd.tmpfiles.rules = [
    "z /sys/class/dmi/id/product_serial 440 root wheel - -"
    "z /sys/class/dmi/id/board_serial 440 root wheel - -"
  ];

  zramSwap = {
    enable = mkDefault true;
    priority = mkDefault 100;
    memoryPercent = mkDefault 50;
    algorithm = mkDefault "zstd";
  };

  services.earlyoom = {
    enable = mkDefault true;
    extraArgs = mkDefault [
      "-M"
      "409600,307200"
      "-S"
      "409600,307200"
    ];
  };

  hardware.bluetooth.enable = mkDefault true;
  boot.extraModprobeConfig = ''
    options btusb reset=1
  '';
  hardware.bluetooth.settings = {
    General = {
      MultiProfile = "multiple";
      FastConnectable = true;
      KernelExperimental = "15c0a148-c273-11ea-b3de-0242ac130004";
    };
    LE = {
      ScanIntervalSuspend = 2240;
      ScanWindowSuspend = 224;
    };
  };

  environment.systemPackages = [ steamos.cecd ];
  services.dbus.packages = [ steamos.cecd ];
  services.udev.packages = [
    steamos.cecd
    steamos.inputattach-cec-units
    steamos.jupiter-hw-support
  ];
  systemd.packages = [
    steamos.cecd
    steamos.inputattach-cec-units
  ];

  systemd.user.services.cecd = {
    overrideStrategy = "asDropin";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "steamos-manager-configure-cecd.service" ];
    after = [ "steamos-manager-configure-cecd.service" ];
  };
}
