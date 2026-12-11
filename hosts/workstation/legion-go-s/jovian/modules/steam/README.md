# hosts/workstation/legion-go-s/jovian/modules/steam

`jovian.steam.*` — the Steam Deck UI ("Game Mode") session: gamescope, autostart into Steam, switching to a desktop session, the updater splash.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `autostart.nix`

- upstream line 97, at `wayland.enable = true;`:

  > Valve uses the default X11 greeter, but ideally you'd never see it anyway
  > and the closure size impact is significantly less this way.

- upstream line 104, at `systemd.services.display-manager.serviceConfig.ExecStartPre =`:

  > replicate vendor failsafe in case the system is rebooted with a broken config

- upstream line 108, at `environment.etc."sddm.conf.d/holo.conf".text = "";`:

  > tell steamos-manager it's allowed to manage our session

- upstream line 111, at `systemd.user.services.jovian-setup-desktop-session = {`:

  > Steam overrides this SOMETIMES seemingly for no reason
  > so we need to force it back to the user's choice.

- upstream line 139, at `++ (map`:

  > Add any globally defined well-known XKB_DEFAULT environment variables to the session
  > This is the closest wayland sessions have to generic keyboard configurations.

### `steam.nix`

- upstream line 42, at `programs.steam = {`:

  > Enable the usual desktop Steam stuff

- upstream line 50, at `boot.kernel.sysctl."net.ipv4.tcp_mtu_probing" = true;`:

  > Enable MTU probing, as vendor does
  > See: https://github.com/ValveSoftware/SteamOS/issues/1006
  > See also: https://www.reddit.com/r/SteamDeck/comments/ymqvbz/ubisoft_connect_connection_lost_stuck/j36kk4w/?context=3

- upstream line 79, at `services.inputplumber = {`:

  > Required by steamos-manager

- upstream line 92, at `systemd.user.services.orca.serviceConfig.EnvironmentFile = "%t/gamescope-environment";`:

  > https://github.com/Jovian-Experiments/steamos-manager/blob/5fecc6bbb47719a65d0b10aacbd0ffe873fb1e43/data/user/orca.service#L9

- upstream line 107, at `after = [ "inputplumber.service" ];`:

  > FIXME: should probably be done upstream

- upstream line 110, at `"/run/wrappers/"`:

  > .../lib/hwsupport/format-device.sh makes an unqualified `umount` call.

- upstream line 114, at `wantedBy = [ "multi-user.target" ];`:

  > https://gitlab.steamos.cloud/holo/steamos-manager/-/issues/1

- upstream line 137, at `services.logind.settings.Login = {`:

  > Conflicts with powerbuttond

- upstream line 146, at `services.udev.extraRules = ''`:

  > From steam-jupiter
  > FIXME: investigate LED stuff

- upstream line 159, at `services.upower = {`:

  > The responsibility for the equivalent action when out of battery charge is
  > taken by a combination of vpower and SteamUI, when it dips below 0.5% (at the
  > time of writing), and it gives a 10 second margin for SteamUI to close.
  > https://github.com/Jovian-Experiments/PKGBUILDs-mirror/blob/holo-main/holo-upower-config/10-holo-defaults.conf

- upstream line 168, at `security.polkit.extraConfig = ''`:

  > This rule allows the user to configure Wi-Fi in Deck UI.
  >
  > Steam modifies the system network configs via
  > `org.freedesktop.NetworkManager.settings.modify.system`,
  > which normally requires being in the `networkmanager` group.

- upstream line 187, at `security.pam.loginLimits = [`:

  > allow lower niceness for Proton processes
  > see: https://github.com/Jovian-Experiments/steamos-customizations-jupiter/blob/jupiter-20260823.1/misc/limits.d/15-proton-nice.conf

- upstream line 199, at `STEAM_ALLOW_DRIVE_ADOPT = mkDefault "0";`:

  > We don't support adopting a drive, yet.

- upstream line 201, at `STEAM_ALLOW_DRIVE_UNMOUNT = mkDefault "1";`:

  > Ejecting doesn't work, either.
