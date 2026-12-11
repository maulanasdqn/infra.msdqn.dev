{ config, lib, ... }:
let
  cfg = config.jovian.workarounds;
in
{
  options = {
    jovian = {
      workarounds = {
        ignoreMissingKernelModules = lib.mkOption {
          default = false;
          type = lib.types.bool;
          description = ''
            Whether to ignore missing kernel modules.
          '';
        };
      };
    };
  };

  config = {
    nixpkgs.overlays = lib.mkIf (cfg.ignoreMissingKernelModules) [
      (_: prev: {
        makeModulesClosure = x: prev.makeModulesClosure (x // { allowMissing = true; });
      })
    ];
  };
}
