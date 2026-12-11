{ config, lib, ... }:

let
  inherit (lib)
    mkDefault
    mkIf
    mkOption
    types
    ;
  cfg = config.jovian.steamos;
in
{
  options = {
    jovian.steamos = {
      enableBluetoothConfig = mkOption {
        default = cfg.useSteamOSConfig;
        defaultText = lib.literalExpression "config.jovian.steamos.useSteamOSConfig";
        type = types.bool;
        description = ''
          Adjust default BlueZ settings to match SteamOS.
        '';
      };
    };
  };

  config = mkIf (cfg.enableBluetoothConfig) {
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
  };
}
