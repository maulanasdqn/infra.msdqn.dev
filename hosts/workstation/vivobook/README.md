# vivobook — Asus Vivobook laptop

NixOS workstation. Asus Vivobook 14 `M1405YA`: Ryzen 7 7730U, 40 GB RAM,
512 GB NVMe (`V-GEN06SM21AR512MTNVME`), Intel AX210 Wi-Fi. On the tailnet it
was `skylalaptop` while it ran Windows.

| File | What |
|---|---|
| `default.nix` | Host config: KDE Plasma, never sleeps |
| `k8s.nix` | Kubernetes lab: three RKE2 nodes in microvm.nix VMs |
| `peripherals.nix` | This laptop's touchpad, microphone, battery limit and fingerprint reader |
| `hardware.nix` | Kernel modules and parameters |
| `disk-config.nix` | disko layout; `install.sh` formats the disk from it |
| `install.sh` | Wipes the NVMe and installs this host from the NixOS installer |

## Peripherals (`peripherals.nix`)

Settings for this laptop's own hardware. They lived in
`profiles/workstation.nix`, which also gave them to the PC, until 2026-12-12.

- **Touchpad.** The ASUP1303 touchpad's firmware locks up when it is
  power-gated, so a udev rule keeps it and its I2C controller (`AMDI0010:03`)
  fully powered. After resume, `touchpad-resume-fix.service` unbinds and
  rebinds the controller. `fix-touchpad` does the same by hand, with a
  notification, and the `sudo` rules let the user run its two `tee` writes
  without a password.
- **Microphone.** `alc256-mic-route` is a user service that points the
  ALC256 capture at the headset mic port, sets 50% gain with no mic boost, and
  makes the RNNoise source from `profiles/workstation.nix` the default input.
- **Battery.** `battery-charge-limit.service` stops charging at 80% at every
  boot, because the laptop stays plugged in. For a full charge before a trip:
  `echo 100 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold`
  (back to 80 at the next boot).
  While the charge is above the limit the laptop runs from the battery even
  with the charger plugged in, and the firmware holds the CPU at about 0.86 GHz
  under full load. It ends by itself once the battery is down to 80%: all
  cores then hold 3.0 GHz at 26 W and 92 °C (measured 2026-12-15). The
  `performance` power profile gave the same all-core clock as `balanced`.
- **Fingerprint.** `fprintd` is on and `sudo` accepts a finger. `login` would
  too, but `default.nix` forces it off. hyprlock accepts a finger when
  `enableTilingWM` is on.

## Kubernetes lab (`k8s.nix`)

A three-node RKE2 cluster to practise deploying on, added 2026-12-18. Each
node is a NixOS VM declared with [microvm.nix](https://github.com/microvm-nix/microvm.nix)
(flake input `microvm`, passed to this host through `mkWorkstation`'s
`modules`), runs QEMU and starts at boot.

| VM | IP | RKE2 role | vCPU | RAM |
|---|---|---|---|---|
| `k8s-cp1` | 10.77.0.11 | server (control plane, etcd) | 4 | 8 GB |
| `k8s-w1` | 10.77.0.12 | agent | 4 | 6 GB |
| `k8s-w2` | 10.77.0.13 | agent | 4 | 6 GB |

- **Network.** systemd-networkd makes the `br-k8s` bridge (10.77.0.1/24) and
  attaches the VMs' tap interfaces; NetworkManager leaves both alone. Inside a VM
  networkd configures only the NIC with the VM's MAC: matching every ethernet
  link also caught the CNI's veth interfaces and cut the node off. The host
  NATs the subnet out and trusts the bridge in its firewall. The VMs have no
  firewall of their own and are reachable from this host and the tailnet.
- **State.** The root filesystem of a VM is a tmpfs. `/var` (40 GB) and
  `/etc/rancher` (the node password RKE2 joins with) are sparse images in
  `/var/lib/microvms/<vm>/`. The machine-id is derived from the VM's name, so
  a node keeps its identity across restarts.
- **Join token.** `k8s-token.service` writes a random token once to
  `/var/lib/microvms/k8s-shared/token`, a directory every VM mounts at `/k8s`.
  It is not in this repo. `k8s-cp1` writes its kubeconfig to the same place.
- **Ingress.** RKE2 1.36 ships Traefik (`rke2-traefik`) as its ingress controller.
- **kubectl.** `k8s-kubeconfig` copies that kubeconfig to `~/.kube/config`,
  pointed at 10.77.0.11, with the context, cluster and user renamed from
  RKE2's `default` to `vivobook-rke2` so it merges with other kubeconfigs.
  `k9s` and `helm` are installed.
- **From the tailnet.** The laptop advertises `10.77.0.0/24` as a Tailscale
  subnet route (`useRoutingFeatures = "server"`), like raspi does for the home
  LAN. The route needs a one-time approval in the admin console. The Macs and
  phones accept routes by default; a Linux client needs `--accept-routes`,
  which on a machine at home also pulls in raspi's `192.168.88.0/24`.
  `nixos-rebuild switch` does not rerun `tailscaled-set.service`; a changed
  flag applies at the next boot or after `sudo systemctl restart
  tailscaled-set`.
- **SSH.** `ssh root@10.77.0.11` (or `.12`, `.13`) with the keys in
  `sshKeys`.

Stop or start a node to practise failures: `sudo systemctl stop
microvm@k8s-w1`. To start over from an empty cluster, stop the three
`microvm@` units and delete `/var/lib/microvms/k8s-*` (the token included).

## FnLock default

The top row acts as media/action keys (volume, brightness, …) **without**
holding Fn; Fn is then needed for F1–F12.

`asus_wmi`'s `fnlock_default` defaults to `Y` (F-keys primary), so it is set to
`0` to make the printed media functions primary instead. Runtime toggle is
**Fn+Esc**.

## KDE Plasma, nothing else

The desktop is Plasma 6 alone, like the Legion Go S's desktop mode: SDDM on
Wayland logs into the `plasma` session. There is no GNOME and no Hyprland.
Before the 2026-12-11 reinstall this config used GNOME with GDM.

Hyprland is off through `workstationVivobookEnableTilingWM = false` in
`config.local.nix`, not by forcing options here. That flag removes the whole
tiling stack from `profiles/workstation.nix` (greetd/ReGreet, the Hyprland and
GTK portal config, hyprlock and its PAM entry, the Sway/Hypr tools, Nautilus
and the GNOME polkit agent) and from the home-manager modules in
`modules/home/hyprland/`, whose GTK and Qt theme settings would otherwise
override Plasma's own. Plasma brings its own file manager (Dolphin), polkit
agent, portals and lock screen.

GNOME's Caffeine extension has no replacement package, and needs none: the
machine never sleeps (below).

## Screenshot shortcut and KDE Wallet

`default.nix` imports `modules/home/plasma/screenshot.nix` into the user's
home-manager, the same module as the Legion Go S: Super+Shift+4 takes a
rectangular screenshot straight to the clipboard without opening Spectacle.
It also imports `modules/home/plasma/keyboard.nix`, which swaps Caps Lock
and Escape in Plasma. See `modules/home/plasma/README.md`.

The GnuPG agent comes from `profiles/workstation.nix`, and Plasma 6 picks
`pinentry-qt` for it. As on the Legion Go S, the `kdewallet` wallet uses GPG
encryption with a key made on the machine on 2026-12-13 that has no
passphrase. The private key stays in `~/.gnupg` there and is not in this repo.

## Never sleeps

Like the Mac mini, the laptop stays reachable for Herdr and Tailscale SSH at
all times. Suspend, hibernate, hybrid sleep and suspend-then-hibernate are
disallowed in `systemd-sleep` (`systemd.sleep.settings.Sleep`), so nothing can
put it to sleep: not the lid, not the power key, not Plasma's idle timer.

Locking and blanking still work. Closing the lid or pressing the power key
locks the session: logind's `HandleLidSwitch`, `HandleLidSwitchExternalPower`
and `HandlePowerKey` are `lock` (the workstation profile's `hibernate` is
overridden), and so are Plasma's own `LidAction` and `PowerButtonAction`
(`32`) in `/etc/xdg/powerdevilrc`, which apply while Plasma holds logind's
lid and power-key inhibitors. Plasma's `AutoSuspendAction` is `0` (do
nothing) on AC, battery and low battery; it still turns the screen off when
idle. `/etc/xdg/powerdevilrc` holds system defaults only: a change in System
Settings → Power Management goes to `~/.config/powerdevilrc`, which wins.

At critical battery UPower and Plasma power off (`criticalPowerAction =
"PowerOff"`, `BatteryCriticalAction=8`) instead of the hybrid sleep or
hibernate they would try by default, which is now refused.

Herdr and Tailscale do not depend on the desktop session. `tailscaled` is a
system service. `herdr-core serve` runs as a transient user unit
(`hc-serve-*.service`) under `user@1000.service`, and `ms` lingers, so a lock,
a logout or the screen turning off leaves both running.

## Do not re-add the ACPI OSI override

An `acpi_osi="Windows 2020"` kernel parameter was removed. It changed Asus DSDT
device enumeration and **hung early boot** at *"Starting Virtual Console"*. If
you are tempted to add it for some ACPI quirk, expect an unbootable machine.

## Performance

Governor tuning is deliberately left alone — see
`../../../modules/nixos/README.md`. This machine uses `amd-pstate-epp` in active
mode with `balance_performance`, which is already correct for Zen3 laptops.

## Same apps as the Macs

Every computer has the same home config, `modules/home/shared.nix`: shell,
editor, tmux, git, ssh, Herdr and every CLI and dev tool. The workstation
profile, through `profiles/desktop.nix`, imports
`../../../modules/nixos/mac-apps.nix`, the Linux equivalents
of the Macs' Homebrew apps (Helium, the Herdr app, Slack, Edge, Android
Studio, …). This machine therefore has what the Macs and the Legion Go S
have.

The embedded tools that used to be listed in `default.nix` (`espflash`,
`esptool`, `probe-rs-tools`, `openocd`, `minicom`, `picocom`, `screen`,
`rpi-imager`, …) and the USB serial udev rules with the `dialout` group moved
into those shared modules on 2026-12-11, so every computer can flash a board.
Rust is `rustup`, as everywhere; it replaced nixpkgs' toolchain here on the
same day.

## History: Windows, then a fresh install

The machine ran this config, with a Gentoo dual-boot on `nvme0n1p4`, until
Windows 11 Home was installed over the whole disk on 2026-10-23. The config
was reworked on 2026-12-10 for a fresh install from `install.sh`: the Gentoo
boot entry, the old filesystem UUIDs and the swapfile `resume_offset` are
gone, and `system.stateVersion` is `27.05`, the release it is reinstalled on.

Before the wipe, everything that existed only on the laptop was copied to
beast at `~/Backups/skylalaptop-2026-12-10` and checked by file count and
byte total: the Windows user folders (Documents, Pictures, OneDrive, Desktop),
`.ssh`, `.claude`, the 45 GB of models in `Development/skyla-deps`, a bundle of
`skyla-kernel` (its local `backup/pre-conventional` branch was never pushed),
and a bundle of the `cosmium-port` branch plus the staged diff from
`cosmium/src`, the Chromium checkout. The BitLocker recovery key is in the
same folder. Every other repo was clean and pushed.

## Disk layout

`disk-config.nix` (disko via clan) **wipes the whole NVMe**, addressed by its
by-id path: a 1 GiB ESP on `/boot`, a 42 GiB swap partition, ext4 on the rest.
The partitions carry explicit `priority` values so the `100%` root comes last.

The swap partition has `resumeDevice = true`, so disko sets
`boot.resumeDevice` and the `resume=` kernel parameter. With 40 GB of RAM,
42 GiB leaves room for a full hibernation image. The old install hibernated to
a swapfile, which needed a `resume_offset` read back from the filesystem after
it was created; a partition does not.

The disk's serial number is a placeholder (`AA000000000000000372`), so its
by-id name looks generic. It is still the only NVMe in the machine.
`install.sh` refuses to run if that path is missing.

## Installing

Secure Boot must be off (F2 at power-on, Security tab): the NixOS installer is
not signed. The Ventoy stick with the NixOS minimal ISO boots from the Esc
boot menu.

In the installer: `sudo nmtui` for Wi-Fi, then either

```sh
git clone https://github.com/maulanasdqn/infra.msdqn.dev
sudo infra.msdqn.dev/hosts/workstation/vivobook/install.sh
```

or `sudo passwd` and drive it over SSH from another machine as described in
`../legion-go-s/README.md` ("Remote install from another machine"), with
this host's script path. After the first boot:
`sudo tailscale up --ssh --hostname=vivobook --operator=ms`.
