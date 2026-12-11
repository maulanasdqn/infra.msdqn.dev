{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkDefault
    mkIf
    mkMerge
    mkOption
    types
    ;

  cfg = config.jovian.devices.steamdeck;
in
{
  options = {
    jovian.devices.steamdeck = {
      enableKernelPatches = mkOption {
        type = types.bool;
        default = cfg.enable;
        defaultText = lib.literalExpression "config.jovian.devices.steamdeck.enable";
        description = ''
          Whether to apply kernel patches if available.
        '';
      };
    };
  };
  config = mkIf (cfg.enableKernelPatches) (mkMerge [
    {
      boot.kernelPackages = mkDefault pkgs.jovianPackages.linuxPackages;
      boot.kernelModules = [
        "hid_nintendo"
        "hid_playstation"
      ];
      boot.kernelParams = [ "fbcon=rotate:1" ];

      jovian.workarounds.ignoreMissingKernelModules = mkDefault true;
    }
  ]);
}
