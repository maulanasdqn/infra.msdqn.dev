{ config, lib, ... }:

let
  inherit (lib)
    mkDefault
    mkIf
    mkMerge
    mkOption
    types
    ;
  cfg = config.jovian.steamos;
  mkJovianDefault = lib.mkOverride 999;
in
{
  options = {
    jovian.steamos = {
      enableSysctlConfig = mkOption {
        default = cfg.useSteamOSConfig;
        defaultText = lib.literalExpression "config.jovian.steamos.useSteamOSConfig";
        type = types.bool;
        description = ''
          Whether to enable SteamOS sysctl configurations
        '';
      };
    };
  };
  config = mkMerge [
    (mkIf (cfg.enableSysctlConfig) {
      boot.kernel.sysctl = {
        "kernel.sched_cfs_bandwidth_slice_us" = mkDefault 3000;
        "kernel.split_lock_mitigate" = mkDefault 0;
        "net.ipv4.tcp_fin_timeout" = mkDefault 5;
        "net.ipv4.tcp_mtu_probing" = mkDefault 1;
        "vm.max_map_count" = mkJovianDefault 2147483642;
      };

      systemd.tmpfiles.settings."10-steamos-mm" = {
        "/sys/kernel/mm/transparent_hugepage/enabled".w.argument = mkDefault "always";
        "/sys/kernel/mm/transparent_hugepage/defrag".w.argument = mkDefault "madvise";
        "/sys/kernel/mm/transparent_hugepage/shmem_enabled".w.argument = mkDefault "advise";
        "/sys/kernel/mm/lru_gen/enabled".w.argument = mkDefault "y";
      };
    })
  ];
}
