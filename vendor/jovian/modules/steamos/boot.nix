{ config, lib, ... }:

let
  inherit (lib)
    mkIf
    mkMerge
    mkOption
    types
    ;
  cfg = config.jovian.steamos;
in
{
  options = {
    jovian.steamos = {
      enableDefaultCmdlineConfig = mkOption {
        default = cfg.useSteamOSConfig;
        defaultText = lib.literalExpression "config.jovian.steamos.useSteamOSConfig";
        type = types.bool;
        description = ''
          Whether to enable SteamOS kernel command line flags.
        '';
      };
    };
  };
  config = mkMerge [
    (mkIf (cfg.enableDefaultCmdlineConfig) {
      boot.kernelParams = [

        "log_buf_len=4M"
        "amd_iommu=off"
        "amdgpu.lockup_timeout=5000,10000,10000,5000"
        "ttm.pages_min=2097152"
        "amdgpu.sched_hw_submission=4"
        "amdgpu.dcdebugmask=0x20000"
        "audit=0"
      ];
    })
  ];
}
