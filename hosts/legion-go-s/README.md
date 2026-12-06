# legion-go-s — Lenovo Legion Go S (83L3, Ryzen Z2 Go)

A Lenovo Legion Go S, model `83L3` ("Legion Go S 8ARP1"): Ryzen Z2 Go, Radeon
680M (Rembrandt, `1002:1681`), MediaTek MT7922 Wi-Fi, SK hynix 512 GB NVMe. It
ships with SteamOS, which names it `steamdeck`. It is **not** a Steam Deck. That
matters for Jovian, see below.

The directory serves two configurations from one user environment:

| File | Used by | What |
|---|---|---|
| `home.nix` | both | The `deck` user: zsh, starship, nixvim, git, CLI tools |
| `steamos.nix` | `homeConfigurations.legion-go-s` | Standalone home-manager on the current SteamOS install |
| `default.nix`, `hardware.nix`, `disk-config.nix` | `nixosConfigurations.legion-go-s` (clan machine) | Full NixOS + Jovian, replacing SteamOS |

The NixOS configuration evaluates, but it has **not been installed or booted**
yet. See "Not yet verified on hardware".

## NixOS + Jovian

Jovian is vendored in `vendor/jovian/`, not used as a flake input. See its
README.

- `jovian.steam.enable` + `autoStart` boots straight into Game Mode as `deck`.
  "Switch to Desktop" in Steam starts the `plasma` session.
- `jovian.decky-loader.enable` provides Decky plugins.
- `jovian.hardware.has.amd.gpu` turns on early KMS and lets Steam's brightness
  slider write the backlight.
- **`jovian.devices.steamdeck` is deliberately off.** It installs Valve Jupiter
  and Galileo hardware support: Steam Deck kernel defaults, BIOS and controller
  firmware updaters, `jupiter-fan-control`, Deck DSP audio and OLED mura
  correction. None of that matches this hardware, and the firmware updaters
  target a different machine. Jovian has no Legion Go S device module.
- `boot.kernelPackages` is Jovian's Valve `neptune` kernel (`7.2.7-valve2` at
  the vendored commit). SteamOS runs `7.2.15-valve1` from the same tree on this
  device, so it is the kernel known to support the Go S. It is not on
  cache.nixos.org, so **it compiles locally**, as do Jovian's gamescope and
  other patched packages. Use `--build-host` on a stronger machine if the
  handheld is too slow.
- `jovian.steamos.*` (on through `useSteamOSConfig`) mirrors SteamOS: kernel
  cmdline, sysctl, zram, earlyoom, bluetooth and automount.
- User, SSH keys, locale and nix settings come from `profiles/base.nix`.
  `profiles/workstation.nix` is not imported: its greetd, regreet and Hyprland
  setup would fight Jovian's autostart display manager.
- Tailscale with `--ssh` and OpenSSH (keys only) are set up like the
  workstations, so clan reaches the device as `deck@legion-go-s`.

### Maximum power

`legion-go-s-max-power.service` runs at boot and again after every resume
(`post-resume.target`), because suspend can put the firmware back to its own
limits. It:

1. sets the `lenovo-wmi-gamezone` platform profile to `custom`, which is the
   only profile where the PPT attributes take effect;
2. writes each PPT attribute of `lenovo-wmi-other-0` to its own `max_value`.
   On this unit that is SPL 40 W, SPPT 43 W and FPPT 53 W, the firmware
   ceiling. `ppt_cpu_cl` (the CPU current limit) stays at its firmware value;
3. sets the CPU governor and EPP to `performance` and turns boost on.

It replaces two hand-made units on the SteamOS install, `legion-maxperf`
(PPT 40/43/53, performance governor, EPP and boost) and `max-performance`
(platform profile `performance`, EPP and boost). Those raced each other: the
`performance` profile throws away custom PPT values. On top of that,
steamos-manager set all three PPTs to the Steam TDP slider's value. The
device ended up at 40/40/40 in `custom`, without the 43 and 53 W boosts.

The same steamos-manager behaviour applies here. **With "TDP limit" switched
on in Steam's Quick Access Menu, Steam writes its slider value (max 40) into
all three PPTs** and the 43/53 W short-term boosts are gone until the next
boot or resume. For maximum power, leave the TDP limit off. The GPU clock is
not forced either. Steam's "Manual GPU clock" (700–2200 MHz) stays in charge,
as it was on SteamOS.

The kernel config pins `HID_LENOVO_GO_S` (the gamepad), `LENOVO_WMI_GAMEZONE`
(platform profile) and `LENOVO_WMI_TUNING` (`lenovo-wmi-other`, the PPT
attributes) as modules through `boot.kernelPatches`. If a kernel update drops
one of them, the build fails instead of booting a device with no gamepad or
power control. The two WMI modules are also listed in `boot.kernelModules`.

### Parity with SteamOS

Checked against the running SteamOS 3.9.7 on this device:

| | SteamOS | Here |
|---|---|---|
| Kernel | `linux-neptune-72` 7.2.15-valve1 | Jovian `neptune` 7.2.7-valve2 |
| Kernel cmdline | `grub-steamos` set | same (`dcdebugmask=0x60000` fixed in vendor); `fbcon`/`fsck.*` not used on NixOS |
| sysctl | `/usr/lib/sysctl.d` | same values (Jovian typo fixed in vendor) |
| THP / MGLRU | `always` / `madvise` / `advise`, MGLRU on | same, via tmpfiles |
| zram | zstd, 50% of RAM, priority 100 | same (`jovian.steamos.enableZram`) |
| Disk swap | 4 GiB `/home/swapfile` | 4 GiB `/var/lib/swapfile` |
| steamos-manager | 26.4.1, `legion-go-s.toml` | 26.4.1, same profile |
| inputplumber | 0.78.0, `50-legion_go_s.yaml` | 0.78.0 |
| gamescope | 3.16.30.2, `lenovo.legiongos.lcd.lua` | 3.16.30.1 |
| CPU scheduler | `none` (`lavd` available) | same (`scx` installed, not started) |
| earlyoom, upower, vpower, dmemcg-booster, powerbuttond | running | enabled by `jovian.steam` |
| gamemode | user service | `programs.gamemode` |
| Decky (`plugin_loader`) | running | `jovian.decky-loader` |
| Audio | stock PipeWire `filter-chain`, no Legion-specific DSP | stock PipeWire |
| Bluetooth | `btusb reset=1`, SteamOS bluez settings | same |

Not carried over: Valve-internal services (`steamos-log-submitter`,
`gpu-trace`, `kdumpst`, `steamos-devkit-service`), `firewalld` (NixOS's
firewall is used), and `jupiter-hibernate-disable`, which has nothing to do
because no hibernation resume device is configured.

### Disk layout

`disk-config.nix` (disko via clan) **wipes the whole NVMe**, addressed by its
stable by-id path: a 1 GiB ESP on `/boot` and ext4 on `/`. The SteamOS A/B
partitions, `/home` and the Steam library are destroyed.

## Installing NixOS

1. **Back up first.** Copy `~/.local/share/Steam/steamapps` (or move games to
   the SD card) so games need not be downloaded again, then save non-Steam
   saves and emulator data, `~/.ssh` and anything else in `/home/deck`.
2. Boot a NixOS installer USB on the Go S, set a root password, connect Wi-Fi
   and note the IP.
3. From a machine with this repo:

   ```sh
   clan machines install legion-go-s --target-host root@<ip>
   ```

   Consider `--update-hardware-config nixos-facter` the first time, so a
   generated hardware report replaces the hand-written `hardware.nix`.
4. After the first boot, log in to Tailscale once: `sudo tailscale up`.

Later updates:

```sh
clan machines update legion-go-s
```

## Not yet verified on hardware

These need checking on the first boot. SteamOS handles them for this device, but
no NixOS config here has been tested on it:

- **Controller.** Steam drives the built-in gamepad through hidraw. Check that it
  works in Game Mode and on the desktop.
- **Display orientation** in gamescope and in Plasma.
- **TDP and performance controls** from the Steam quick-access menu
  (`steamos-manager`).
- **Suspend and resume** from the power button, and battery life.
- **Wi-Fi and Bluetooth** on the MT7922 with this kernel.

## SteamOS mode (`steamos.nix`)

Valid until NixOS is installed.

### Where the store lives

SteamOS 3.5+ ships an empty `/nix` mountpoint and bind-mounts it from
`/home/.steamos/offload/nix` (`nix.mount`). The store lives on the `/home`
partition and survives OS updates.

`/home` was 98% full (12 GB free) when this host was added, so the package list
in `home.nix` is deliberately lean: it does **not** import
`modules/home/packages/cli.nix`. That file brings the Rust toolchain, Go,
ffmpeg, imagemagick and docker tooling, several GB in all. `nix.gc` runs weekly
(a systemd user timer) and deletes generations older than 7 days. The
home-manager gc timer finds `nix-collect-garbage` through `nix.package`, which
is why `nix.package = pkgs.nix` is set.

### Installing Nix

Needs `sudo`:

```sh
curl -fsSL -o nix-installer https://install.determinate.systems/nix/nix-installer-x86_64-linux
chmod +x nix-installer
sudo sh -c 'systemctl stop nix.mount && ./nix-installer install steam-deck --prefer-upstream-nix --no-confirm'
```

Both flags are required (installer v3.24.5):

- `--prefer-upstream-nix`: Determinate Nix installs `determinate-nixd` to
  `/usr/local/bin`, which is on SteamOS's read-only root. Without the flag the
  install fails with `Read-only file system (os error 30)`.
- `systemctl stop nix.mount` first: the planner's "Clean the
  `/home/.steamos/offload/nix` directory" step deletes that directory while
  SteamOS still has it bind-mounted on `/nix`. `/nix` is left pointing at a
  `//deleted` inode, and the install fails with
  `Creating directory /nix/var: No such file or directory`. With the mount
  stopped, the planner cleans a plain directory and then starts `nix.mount`
  again itself.

If an install half-fails, run `sudo /nix/nix-installer uninstall --no-confirm`,
then `findmnt /nix`. If the source ends in `//deleted`, run `umount /nix`,
`mkdir -p /home/.steamos/offload/nix` and `systemctl start nix.mount`.

### Applying

```sh
nix run home-manager -- switch --flake .#legion-go-s -b backup
```

After the first switch, the `build-system` alias runs the same command.

### Login shell

`deck`'s login shell is SteamOS's own `/usr/bin/zsh`. It reads the
home-manager-generated `~/.zshrc`, which refers only to `/nix/store` paths, so
no `chsh` is needed. The installer hooks `nix-daemon.sh` into `/etc/zshrc`,
`/etc/zsh/zshrc` and `/etc/bashrc`.

The hand-written `~/.zshrc` and `~/.zprofile` from before Nix were moved to
`*.backup` on the first switch. Their only extras were `~/.volta/bin`,
`~/.opencode/bin` and `VOLTA_HOME`, and they live in `steamos.nix`.

### Notes

- `targets.genericLinux.enable` sets up `XDG_DATA_DIRS`, locales and terminfo
  so Nix-installed programs behave on a non-NixOS distro. Its `gpu` part is off:
  it wants a root `non-nixos-gpu-setup` service, and nothing here is a GUI or GL
  app.
- git is configured inline in `home.nix`: `modules/home/git/` wraps itself in
  `home-manager.users.<name>` and cannot be imported into a standalone config.
- `build-system` is `mkForce`d because the shared zsh aliases point it at
  nix-darwin.
- Splitting the original single file into `home.nix` and `steamos.nix` changed
  only the order of entries in the `home-manager-path` buildEnv. A diff of the
  built profile against the active generation showed identical contents.
