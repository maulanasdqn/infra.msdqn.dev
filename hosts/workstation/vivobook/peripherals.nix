{
  lib,
  pkgs,
  username,
  enableTilingWM,
  ...
}:
{
  systemd.user.services.alc256-mic-route = {
    description = "Route ALC256 capture to headset mic with sane gain";
    wantedBy = [ "default.target" ];
    after = [ "pipewire.service" "wireplumber.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 2";
    };
    script = ''
      ${pkgs.pulseaudio}/bin/pactl set-source-port \
        alsa_input.pci-0000_03_00.6.analog-stereo \
        analog-input-headset-mic || true
      ${pkgs.pulseaudio}/bin/pactl set-source-volume \
        alsa_input.pci-0000_03_00.6.analog-stereo 50% || true
      ${pkgs.pulseaudio}/bin/pactl set-source-mute \
        alsa_input.pci-0000_03_00.6.analog-stereo 0 || true
      ${pkgs.pulseaudio}/bin/pactl set-default-source rnnoise_source || true
      ${pkgs.alsa-utils}/bin/amixer -c 1 sset 'Capture' 50% || true
      ${pkgs.alsa-utils}/bin/amixer -c 1 sset 'Headset Mic Boost' 0 || true
    '';
  };

  services.udev.extraRules = ''
    # ASUP1303 touchpad firmware locks up if power-gated. Keep it fully powered.
    SUBSYSTEM=="i2c", KERNEL=="i2c-ASUP1303:00", ATTR{device/power/control}="on"
    ACTION=="add", SUBSYSTEM=="platform", KERNEL=="AMDI0010:03", ATTR{power/control}="on"
  '';

  security.sudo.extraRules = [{
    users = [ username ];
    commands = [{
      command = "/run/current-system/sw/bin/tee /sys/bus/platform/drivers/i2c_designware/unbind";
      options = [ "NOPASSWD" ];
    } {
      command = "/run/current-system/sw/bin/tee /sys/bus/platform/drivers/i2c_designware/bind";
      options = [ "NOPASSWD" ];
    }];
  }];

  systemd.services.touchpad-resume-fix = {
    description = "Reset I2C touchpad after resume";
    wantedBy = [ "post-resume.target" ];
    after = [ "post-resume.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "touchpad-resume-fix" ''
        DRV=/sys/bus/platform/drivers/i2c_designware
        DEV=AMDI0010:03
        if [ -e "$DRV/$DEV" ]; then
          echo "$DEV" > "$DRV/unbind" || true
          sleep 2
          echo "$DEV" > "$DRV/bind" || true
        fi
      '';
    };
  };

  # asus_wmi adds the threshold file some time after BAT0 appears, so wait for it.
  systemd.services.battery-charge-limit = {
    description = "Stop charging the battery at 80%";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      f=/sys/class/power_supply/BAT0/charge_control_end_threshold
      for _ in $(seq 30); do
        [ -e "$f" ] && break
        sleep 1
      done
      echo 80 > "$f"
    '';
  };

  services.fprintd.enable = true;

  security.pam.services = {
    sudo.fprintAuth = true;
    login.fprintAuth = true;
  }
  // lib.optionalAttrs enableTilingWM {
    hyprlock.fprintAuth = true;
  };

  environment.systemPackages = with pkgs; [
    (writeShellScriptBin "fix-touchpad" ''
      DRV=/sys/bus/platform/drivers/i2c_designware
      DEV=AMDI0010:03
      ${libnotify}/bin/notify-send -t 2000 "Touchpad" "Resetting controller..."
      echo "$DEV" | sudo tee "$DRV/unbind" > /dev/null 2>&1 || true
      sleep 1
      echo "$DEV" | sudo tee "$DRV/bind" > /dev/null 2>&1 || true
      sleep 2
      EV=$(grep -A6 "ASUP.*Touchpad" /proc/bus/input/devices | grep "Handlers" | grep -oE "event[0-9]+" | head -1)
      if timeout 1 dd if=/dev/input/$EV bs=24 count=1 of=/dev/null 2>/dev/null; then
        ${libnotify}/bin/notify-send -t 2000 "Touchpad" "Recovered"
      else
        ${libnotify}/bin/notify-send -u critical "Touchpad" "Reset failed - try Fn+F6 or reboot"
      fi
    '')
  ];
}
