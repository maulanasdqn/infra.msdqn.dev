# legion-go-s — Lenovo Legion Go S (83L3, Ryzen Z2 Go)

A Lenovo Legion Go S, model `83L3` ("Legion Go S 8ARP1"): Ryzen Z2 Go, Radeon
680M (Rembrandt, `1002:1681`), MediaTek MT7922 Wi-Fi, SK hynix 512 GB NVMe. It
ships with SteamOS, which names it `steamdeck`. It is **not** a Steam Deck, so
none of the Steam Deck hardware support is installed; see "Game Mode" below.

The directory is one NixOS configuration, `nixosConfigurations.legion-go-s`
(a clan machine):

| File | What |
|---|---|
| `home.nix` | The `deck` user: `modules/home/shared.nix`, the home config of every computer, plus the Game Mode shortcut and lsfg-vk |
| `default.nix`, `hardware.nix`, `disk-config.nix` | Full NixOS, replacing SteamOS. `default.nix` imports `profiles/desktop.nix`, which every NixOS computer shares, and the Macs' Android SDK |
| `background-services.nix` | Background services that neither gaming nor herdr needs, turned off; see "Background services" |
| `gaming.nix` and the files it imports, `pkgs/` | SteamOS's Game Mode on NixOS; see "Game Mode" |

The device runs the NixOS configuration. SteamOS is gone from the NVMe.

## Status (2026-12-06)

NixOS with Game Mode is installed and in daily use, and the owner has tested it on the
hardware: it works the same as SteamOS did. See "Verified on hardware" for the
list.

The standalone home-manager config for SteamOS (`steamos.nix`,
`homeConfigurations.legion-go-s`) was removed on 2026-12-12, because the device
no longer runs SteamOS. Commit `c0b4684` is the last one that has it, together
with its install notes (the `/nix` offload mount and the Determinate installer
flags), in case SteamOS is ever reinstalled.

## NixOS with Game Mode

- `game-mode.nix` boots straight into Game Mode as `deck` (SDDM autologin into
  the `gamescope-wayland` session). "Switch to Desktop" in Steam starts the
  `plasma` session.
- `decky.nix` runs Decky Loader for plugins.
- **Silent boot.** Plymouth with the `bgrt` theme keeps the Lenovo firmware
  logo on screen from power-on, with a spinner, until Steam starts.
  The `steam-updater-splash` service makes Steam's own loading screen show
  the same logo. The default `steamos` splash crops the Deck artwork to 16:9 on
  this 16:10 panel. The systemd initrd hands off to Plymouth cleanly. It is
  the only initrd NixOS 27.05 has, so `boot.initrd.systemd.enable` and
  `boot.initrd.verbose` are gone from the config; the kernel parameters below
  do the silencing on their own.
  `quiet`, `loglevel=3` and the `udev`/`show_status` parameters keep kernel
  and systemd text off the screen. A failed unit still prints, because
  `show_status=auto` shows errors.
- **`boot.loader.timeout = 0`** skips the systemd-boot menu, which saved about
  5 s per boot. Hold Space (or tap it repeatedly) while powering on to bring the
  menu back and pick an older generation.
- `amd-gpu.nix` turns on early KMS and lets Steam's brightness slider write
  the backlight.
- **No Steam Deck hardware support.** Valve's Jupiter and Galileo support
  (Steam Deck kernel defaults, BIOS and controller firmware updaters,
  `jupiter-fan-control`, Deck DSP audio, OLED mura correction) matches none
  of this hardware, and its firmware updaters target a different machine. It
  was never enabled and has been deleted; see "Game Mode".
- `boot.kernelPackages` is Valve's `neptune` kernel from `pkgs/linux`
  (`7.2.7-valve2`). SteamOS runs `7.2.15-valve1` from the same tree on this
  device, so it is the kernel known to support the Go S. It is not on
  cache.nixos.org, so **it compiles locally**, as do gamescope and the other
  patched packages in `pkgs/`. Use `--build-host` on a stronger machine if
  the handheld is too slow.
- `steamos-parity.nix` mirrors SteamOS: kernel cmdline, sysctl, zram,
  earlyoom, bluetooth, HDMI-CEC and SD card automount.
- `profiles/desktop.nix` is the part every NixOS computer shares: the user,
  SSH keys, locale and nix settings from `profiles/base.nix`, NetworkManager,
  the firewall, Docker, nix-ld, the fonts and the Mac apps.
  `profiles/workstation.nix` is not imported: its greetd, regreet and Hyprland
  setup would fight Game Mode's autostart display manager, and its
  `performance.nix` would override the SteamOS tuning in `steamos-parity.nix`.
- Tailscale with `--ssh` and OpenSSH (keys only) also come from
  `profiles/desktop.nix`, so clan reaches the device as `deck@legion-go-s`.

### Building on the device: disk space

A nixpkgs bump changes the `neptune` kernel derivation, and it is not cached,
so the device compiles it again: about 1.5 hours, and a build directory that
grows to roughly 27 GB (the kernel config builds debug info into every
object). The NVMe holds the Steam library, so a switch after a nixpkgs bump
can run out of space mid-build; on 2026-12-10 the first attempt failed with
"No space left on device" while linking modules, and the second had to be
stopped at 2 GB free.

The SD card is ext4 with room to spare, so put Nix's build directory there for
the duration of the build:

```sh
sudo mkdir -p "/run/media/deck/SD Card 512GB/.nix-builds"
sudo mount --bind "/run/media/deck/SD Card 512GB/.nix-builds" /nix/var/nix/builds
sudo nixos-rebuild switch --flake ~/infra.msdqn.dev#legion-go-s
sudo umount /nix/var/nix/builds
```

The bind mount lasts until reboot. Finished outputs are still written to
`/nix/store` on the NVMe, which needs a few GB, not 27.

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

**The sustained limit is heat, not the PPT.** Measured on 2026-12-14 with
stress-ng and vkmark, 20-25 s each: the CPU alone reaches 100 °C at 34 W, and
CPU plus GPU reaches 99-101 °C at 38-43 W, with the GPU at 2200 MHz and the
CPU down to about 1.6 GHz. The battery also drains about 3 W on the charger
under that load. Better airflow is worth more than any further setting. Tried
on the same day, without effect, and so not configured:

- `pcie_aspm` policy `performance`: NVMe 4K random reads stay at 25-26k IOPS;
- `ppt_cpu_cl` above 23: the firmware ignores the write, although it reports a
  maximum of 30.

`lenovo_wmi_other` reports fan tuning as unsupported here. Its
`relax_fan_constraint` option bypasses that check, but a wrong RPM can stop the
fan, so it stays off.

### CPU mitigations are off

`default.nix` boots with `mitigations=off`, the owner's choice on 2026-12-14
for a little more CPU speed. It turns off the kernel's defences against
speculative execution attacks (Spectre, SRSO, TSA and the like), so hostile
code running here, such as in a web page or a container, has an easier time
reading memory it should not. The gain has not been measured. To undo it,
remove the parameter, switch and reboot.

### Memory tuning

`default.nix` sets sysctls that SteamOS does not, to avoid stutter when a game
fills the 11 GiB that are left after the 4 GiB of VRAM:

| sysctl | Why |
|---|---|
| `vm.swappiness = 150` | Swap is zram first, so moving idle pages there is cheaper than dropping game files from the cache and reading them again |
| `vm.page-cluster = 0` | No swap readahead: zram has no seek cost |
| `vm.watermark_scale_factor = 125`, `vm.watermark_boost_factor = 0` | kswapd starts earlier, so a game's own threads stall less in direct reclaim |
| `vm.compaction_proactiveness = 0` | No background compaction during a game |
| `kernel.nmi_watchdog = 0` | Frees a performance counter and its periodic interrupt |

### Background services

The device is for games and herdr, so `background-services.nix` turns off what
neither needs:

| Service | State | To use it |
|---|---|---|
| Docker | not started at boot, the socket stays | run any `docker` command |
| `pritunl-client` (VPN daemon) | installed, not started | `sudo systemctl start pritunl-client` |
| ModemManager, GeoClue | off | no cellular modem here; KDE loses automatic location |
| fwupd | off, with its refresh timer | enable it again for firmware updates through `fwupdmgr` |
| Baloo (`kde-baloo`, `kde-baloo-idle-monitor`) | masked | KDE has no file content search |
| Akonadi (`akonadi_control`) | masked | KMail, Kontact and Merkuro do not work without it |
| KUnifiedPush, Discover's update notifier | masked | the Discover app itself still works |

Kept on purpose: Tailscale and sshd (herdr's remote connections), Decky,
InputPlumber, Bluetooth, earlyoom, vpower, dmemcg-booster and `cecd` (games and
docking), and `power-profiles-daemon`, which steamos-manager talks to.

### Parity with SteamOS

Checked against the running SteamOS 3.9.7 on this device:

| | SteamOS | Here |
|---|---|---|
| Kernel | `linux-neptune-72` 7.2.15-valve1 | `neptune` 7.2.7-valve2 (`pkgs/linux`) |
| Kernel cmdline | `grub-steamos` set | same (`dcdebugmask=0x60000`, see "Local changes"); `fbcon`/`fsck.*` not used on NixOS |
| sysctl | `/usr/lib/sysctl.d` | same values (upstream typo fixed, see "Local changes"), plus "Memory tuning" |
| THP / MGLRU | `always` / `madvise` / `advise`, MGLRU on | same, via tmpfiles |
| zram | zstd, 50% of RAM, priority 100 | same (`steamos-parity.nix`) |
| Disk swap | 4 GiB `/home/swapfile` | 4 GiB `/var/lib/swapfile` |
| steamos-manager | 26.4.1, `legion-go-s.toml` | 26.4.1, same profile |
| inputplumber | 0.78.0, `50-legion_go_s.yaml` | 0.78.0 |
| gamescope | 3.16.30.2, `lenovo.legiongos.lcd.lua` | 3.17.1, newer than SteamOS on purpose; see `pkgs/gamescope/README.md` |
| CPU scheduler | `none` (`lavd` available) | same (`scx` installed, not started) |
| earlyoom, upower, vpower, dmemcg-booster, powerbuttond | running | enabled by `game-mode.nix` |
| gamemode | user service | `programs.gamemode` |
| Decky (`plugin_loader`) | running | `decky.nix` |
| Audio | stock PipeWire `filter-chain`, no Legion-specific DSP | stock PipeWire |
| Bluetooth | `btusb reset=1`, SteamOS bluez settings | same |

Not carried over: Valve-internal services (`steamos-log-submitter`,
`gpu-trace`, `kdumpst`, `steamos-devkit-service`), `firewalld` (NixOS's
firewall is used), and `jupiter-hibernate-disable`, which has nothing to do
because no hibernation resume device is configured.

### Game Mode

| File | What |
|---|---|
| `gaming.nix` | Imports the five below, and nothing else |
| `decky.nix` | Decky Loader, running plugins as the `decky` system user, and the `hide-slow-charger` plugin from `decky-plugins/` |
| `pkgs/` | The packages, as the `pkgs.steamosPackages` overlay scope; see `pkgs/README.md` |
| `amd-gpu.nix` | `amdgpu` in the initrd for early KMS, and write access to the backlight for Steam's brightness slider |
| `game-mode.nix` | Steam and the gamescope session: SDDM autologin, steamos-manager, InputPlumber, powerbuttond, vpower, dmemcg-booster, the `scx` unit (installed, not started), the session environment and the updater splash |
| `steamos-parity.nix` | SteamOS's defaults: kernel cmdline, sysctl, THP and MGLRU, zram, earlyoom, BlueZ settings, HDMI-CEC, SD card automount, a readable product serial |

All of it comes from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS)
at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (2026-10-22), under the MIT
licence in `pkgs/COPYING`. That is the last upstream commit tested against
nixpkgs of 2026-10-16; the next one (`12c2f35`) moves to newer nixpkgs. Until
2026-12-11 this was a copy of upstream's module tree (`vendor/jovian`, then
`jovian/` here) driven by `jovian.*` options. On that day:

1. The Steam Deck device modules, `jovian.workarounds` and 13 packages
   nothing here builds were deleted (Deck firmware and BIOS updates, fan
   control, gyro, DSP audio, Valve's Mesa and PipeWire, `kcgroups`,
   `plasma-foreground-booster`, `linux-firmware-holo`, the hardware survey).
   The system changed by one udev line: `hw-support.nix` chmod'ed the
   brightness files of `i2c-ANX7580A:00`, the Steam Deck OLED's display
   bridge, whenever AMD backlight control was on. This device has no such
   bridge (`/sys/bus/i2c/devices` lists none), so the rule never fired.
2. The modules were written out as the plain config in the files above, with
   this device's values filled in (user `deck`, desktop session `plasma`,
   splash `bgrt`, Decky as `decky`), keeping upstream's `mkDefault`,
   `mkForce` and `mkAfter` priorities. The toplevel `drvPath` stayed
   `aygdvfrv…`, the system already running.
3. The names this repo owns lost "jovian": the user unit
   `jovian-setup-desktop-session` is `steam-desktop-session`, the service
   `jovian-updater-logo-helper` is `steam-updater-splash`, the splash moved
   from `/run/jovian/steam-splash.png` to `/run/steam-updater/splash.png`,
   and a polkit rule comment was reworded. `nix-diff` showed only those two
   units, the polkit rules file and the session environment file changing.
4. The packages lost upstream's names as well (`jovian-stubs` became
   `steamos-stubs`, and so on); see `pkgs/README.md`. Only the credit, the
   licence and the source URLs still say Jovian.

`gaming.nix` exists for list order. NixOS merges definitions from deeper
imports first, and the kernel cmdline, the udev rules, the udev, D-Bus and
systemd package lists and `environment.systemPackages` all end up in
derivations in that order. One level below `default.nix`, the files merge
in the order they had as Jovian modules; imported straight from
`default.nix`, those lists come out reordered and the system's hash changes
although nothing installed does. For the same reason `steamos-parity.nix`
lists the udev packages as `cecd`, `inputattach-cec-units`,
`jupiter-hw-support`, the order upstream's CEC and automount modules
produced.

Upstream's notes on the code, carried over from its comments:

- `game-mode.nix`
  - SDDM runs on Wayland: Valve uses the X11 greeter, but with autologin it is
    never seen, and Wayland costs less closure.
  - `display-manager`'s `ExecStartPre` deletes
    `/etc/sddm.conf.d/zzt-steamos-temp-login.conf`, Valve's failsafe for a
    reboot with a broken config. The empty `/etc/sddm.conf.d/holo.conf`
    tells steamos-manager it may manage the session.
  - Steam sometimes resets the default desktop session, so
    `steam-desktop-session` sets it back to `plasma` at every graphical
    session.
  - Any global `XKB_DEFAULT_*` variable is copied into the gamescope
    session, the closest a Wayland session has to a keyboard config.
  - `net.ipv4.tcp_mtu_probing` as Valve has it (ValveSoftware/SteamOS#1006).
  - InputPlumber is required by steamos-manager, which starts after it, has
    `/run/wrappers` on its `PATH` (`format-device.sh` calls a bare `umount`),
    and is wanted by `multi-user.target` (steamos-manager issue 1).
  - logind ignores the power key: powerbuttond handles it.
  - The `uaccess` udev rules come from Valve's `steam-jupiter`.
  - UPower's critical action is `Ignore`: vpower and the Steam UI shut down
    below 0.5% charge, with a 10-second margin for Steam to close.
  - The polkit rule lets Steam change system network configs
    (`org.freedesktop.NetworkManager.settings.modify.system`), which would
    otherwise need the `networkmanager` group, so Wi-Fi works from the
    Steam UI.
  - `nice -8` is allowed for Proton (`15-proton-nice.conf`).
  - `STEAM_ALLOW_DRIVE_ADOPT=0` and `STEAM_ALLOW_DRIVE_UNMOUNT=1`: adopting a
    drive is not supported, and neither is ejecting.
- `steamos-parity.nix`
  - The cmdline is `grub-steamos` from `jupiter-hw-support`. Valve's notes:
    `amdgpu.lockup_timeout` sets the GPU reset timeout per ring (GFX 5 s,
    compute 10 s, SDMA 10 s, video 5 s); `ttm.pages_min` is 8 GB in 4 KiB
    pages, the minimum for decent gaming; `amdgpu.sched_hw_submission=4`
    avoids bubbles of idle work and is the most RDNA2 and RDNA3 both take.
    `fbcon=rotate:1` is Steam Deck only and `fbcon=vc:4-6` is left out.
  - The sysctls come from `steamos-customizations-jupiter`.
    `tcp_fin_timeout=5` lets games that are killed and restarted quickly
    reuse their TCP ports. `vm.max_map_count` is `MAX_INT` minus the ELF core
    margin, at priority 999 so any other setting wins.
  - earlyoom and zram match Holo's `holo-earlyoom` and `holo-zram-swap`; the
    BlueZ settings match SteamOS's `bluez` package, and `KernelExperimental`
    enables LL privacy and offload codecs.
- `amd-gpu.nix`: firmware is needed in stage 1 for early KMS.
- `decky.nix`: Decky Loader has to run as root (since 2023); it setuids to
  `decky` to run plugins.

#### Local changes

Differences from upstream `20fc34c`, from comparing a live SteamOS 3.9.7
install (Holo, `jupiter-hw-support` 3.9.20261028.1):

| File | Change | Why |
|---|---|---|
| `steamos-parity.nix` | `amdgpu.dcdebugmask` `0x20000` → `0x60000` | SteamOS's `/etc/default/grub-steamos` now sets `0x60000`. The added `0x40000` bit turns off the custom backlight brightness curve, which left only 97% of the brightness range usable. |
| `steamos-parity.nix` | `kernel.sched_cfs_bandwidth_slice_u` → `…_us` | Upstream typo: the key does not exist, so SteamOS's 3000 µs slice was never applied. |
| `steamos-parity.nix` | drop `sched_latency_ns`, `sched_min_granularity_ns`, `sched_wakeup_granularity_ns`, `sched_migration_cost_ns`, `sched_nr_migrate` | None of them exists under EEVDF (kernel ≥ 6.6), and SteamOS's `20-sched.conf` does not set them. `systemd-sysctl` only logged a failure for each. |
| `steamos-parity.nix` | add `net.ipv4.tcp_mtu_probing = 1` | SteamOS `20-mtu-probing.conf`. |
| `steamos-parity.nix` | THP `enabled=always`, `defrag=madvise`, `shmem_enabled=advise`, MGLRU on (tmpfiles) | The values SteamOS runs with. Set at runtime so they hold whatever the kernel config defaults are. |
| `steamos-parity.nix` | `options btusb reset=1` | Shipped by SteamOS's `bluez` package (`bluetooth-usb.conf`). |
| `game-mode.nix` | `services.scx` → a hand-written `systemd.services.scx` plus `pkgs.scx.rustscheds` in `environment.systemPackages` | nixpkgs of 2026-12-01 removed the `services.scx` module (it points at `services.scx-loader`, a different daemon). The unit copies what the old module generated — same `ExecStart` with `SCX_SCHEDULER_OVERRIDE`/`SCX_FLAGS_OVERRIDE`, same `sched_ext` condition and start limits — and keeps `wantedBy` empty, so `lavd` stays installed but not started. Upstream made the same move after `20fc34c`. |

Not carried over from SteamOS, on purpose:

- `kernel.pid_max = 4194304`: NixOS already sets the same value.
- inotify limits: SteamOS has `max_user_instances = 1024`, and NixOS's own
  default is a higher 524288.
- `fbcon=vc:4-6`, `fsck.mode=auto` and `fsck.repair=preen` on the cmdline: they
  belong to Holo's VT layout and its dracut initrd, and NixOS does fsck itself.

#### Updating from upstream

Upstream changes do not arrive on their own. To take a newer Jovian-NixOS
commit, diff `20fc34c..<new>` for `modules/steam`, `modules/steamos`,
`modules/hardware/amd`, `modules/decky-loader.nix` and `pkgs/`, and apply by
hand: module changes go into the files above with this device's values,
package changes into `pkgs/`. Keep the local changes, then bump the commit here
and in the package READMEs. From `c627ed9` on, upstream asserts NixOS
`>= 27.05`, which this repo's nixpkgs already is.

### No "Slow Charger" dialog

Steam shows its "Slow Charger" dialog every time the AC state turns to
`ConnectedSlow`, which the client reports whenever the charger is plugged in
but `BAT0` says `Discharging`. With the TDP slider at its 40 W maximum (and
`legion-go-s-max-power`), a game draws a few watts more than the stock 65 W
charger delivers: on 2026-12-13 RE2 drained the battery at about 4.5 W while
plugged in (94% to 62% in three hours) and charged at 20-31 W as soon as it
quit. The dialog is right, but the owner keeps the TDP at its maximum and does
not want it, so it is turned off.

`decky-plugins/hide-slow-charger` is a passive Decky plugin (no `main.py`, an
ES module bundle written by hand, nothing to build). It sets
`SystemPowerStore.m_bShowingConnectedSlowDetails` to `true`, the flag Steam
uses to avoid opening the dialog twice, and checks it again every 5 s, so
`ShowConnectedSlowDetails()` never opens it. The battery icon, percentage and
charging state in the Quick Access Menu are untouched; only the dialog is
gone. Unloading the plugin clears the flag. `decky.nix` copies the plugin into
`/var/lib/decky-loader/plugins` at every start, because Decky chowns
`plugin.json` and so cannot load it from the read-only store.

The battery still drains slowly during heavy games on the charger. The USB-C
contract wattage cannot be read on Linux here: `ucsi_acpi` reports
`voltage_max` and `current_max` as 0 and no source PDOs, so only a USB-C power
meter shows what the charger negotiates.

### GnuPG and KDE Wallet

`default.nix` turns on `programs.gnupg.agent`. The Plasma 6 module already
picks `pinentry-qt`, so a GnuPG prompt shows up as a Qt dialog. The `kdewallet` wallet
uses GPG encryption, with a key made on the device on 2026-12-13
(`gpg --quick-gen-key`, ed25519/cv25519, no expiry). The key has **no
passphrase**, on purpose: the device autologins, so a passphrase would bring
up pinentry at every login the first time the wallet opens. The private key
is only in `~/.gnupg` on the device and is not in this repo or in `secrets/`.

### Screenshot shortcut

`home.nix` imports `modules/home/plasma/screenshot.nix`: Super+Shift+4 takes a
rectangular screenshot straight to the clipboard without opening Spectacle.
It also imports `modules/home/plasma/keyboard.nix`, which swaps Caps Lock
and Escape in Plasma. See `modules/home/plasma/README.md`.

### Desktop apps, browser and herdr

`home.nix` imports `modules/home/shared.nix`, the home config every computer
shares: zsh, starship, nixvim (with claudecode.nvim), tmux, git, the ssh
aliases, Herdr's CLI and config, the Docker and Laravel aliases, and the
`cli.nix` and `dev.nix` package lists. `herdr --remote legion-go-s` works from
every tailnet machine. Before 2026-12-11 `home.nix` had its own shorter list
and no tmux config, no claudecode.nvim and only one ssh alias.

On Linux `shared.nix` also makes Helium the default for http(s) and HTML
through `xdg.mimeApps`, registers Claude Code's `claude-cli://` handler, and
`force`s `~/.config/mimeapps.list`; `modules/home/README.md` explains why.
`dev.nix` installs `wl-clipboard` and `xclip` on Linux, so image paste works
in Claude Code and OpenCode (both read the clipboard through `wl-paste` or
`xclip`) and tmux copies with `wl-copy`.

The Helium browser and the Herdr desktop app (`pkgs/herdr-app`, with
`herdr-core`) come from `modules/nixos/mac-apps.nix` through `profiles/desktop.nix`. The
app's first start turns on linger for `deck` so the core keeps running
between logins. OpenCode (`opencode`) comes from `dev.nix` and `claude-code`
from `cli.nix`.

To reach the laptop from the Herdr app here, add the machine `vivobook`
(Settings → Machines). `modules/home/ssh` declares that SSH alias, which points at
`ms@vivobook.tail17c1ab.ts.net`. The laptop runs NixOS with Tailscale SSH, so
no key is installed for `deck`; `StrictHostKeyChecking accept-new` lets Herdr
connect non-interactively the first time. Until the 2026-12-11 reinstall the
alias was `skylalaptop`, the Windows install, reached through Windows OpenSSH
with `deck`'s own key.

### Same apps as the Macs

Since 2026-12-10 the device installs what the Macs install, from nixpkgs. It
comes from two places, now that `apps.nix` is gone (2026-12-12):

- `modules/nixos/mac-apps.nix`: `glab` and `clan-cli`, the Homebrew
  equivalents below, and the USB serial rules for the embedded tools. The
  Macs' dev tool list (`awscli2`, `kubectl`, `go`, `rustup`, `volta`,
  `google-cloud-sdk`, …) comes from `modules/home/shared.nix` through
  `home.nix`.
- `profiles/desktop.nix` imports `mac-apps.nix` and adds the fonts (the Macs'
  three Nerd Fonts and Noto), nix-ld and Docker, the same as on the
  workstations.
- `default.nix` imports `modules/darwin/android.nix`, the Macs' Android SDK
  (platforms 34 and 35, NDK 27.2), JDK 17, Gradle, Kotlin and scrcpy, with
  `ANDROID_HOME` and `JAVA_HOME`. It has no emulator or system images; the
  workstations' `modules/nixos/android.nix` does.

The nixpkgs equivalent of each Homebrew formula and cask:

| Mac (Homebrew) | Here (nixpkgs) |
|---|---|
| `chromium`, `slack`, `postman`, `discord`, `kitty`, `mitmproxy`, `proton-pass`, `microsoft-edge`, `android-studio` | same name |
| `raspberry-pi-imager` | `rpi-imager` |
| `obs` | `obs-studio` |
| `protonvpn` | `proton-vpn` |
| `pritunl` | `pritunl-client`, plus its root daemon `pritunl-client.service`, which the GUI talks to |
| `microsoft-teams` | `teams-for-linux`, unofficial: Microsoft has no Linux desktop app |
| `figma` | `figma-linux`, unofficial: Figma has no Linux desktop app |
| `helium-browser`, `herdr-app` | `pkgs/helium-browser`, `pkgs/herdr-app` |
| `postgresql@17`, `php@8.3` | `postgresql_17` and PHP 8.3 with the Laravel extensions, from `modules/home/laravel` on every computer (packages only, no database service, as on the Macs) |
| `poppler` | `poppler-utils` |
| `apktool`, `jadx`, `maven`, `shaderc` | same name |
| `gstreamer` | `gst_all_1.gstreamer` plus the base, good, bad and ugly plugin sets, which the Homebrew formula bundles |
| `llama.cpp` | `llama-cpp-vulkan`, so it runs on the Radeon 680M as the Mac build runs on Metal |
| Colima and the Docker CLI (`modules/home/docker`) | `virtualisation.docker` from `profiles/desktop.nix`. Here `background-services.nix` turns off the start at boot, so it starts on the first `docker` command. `deck` is in the `docker` group. |

Left out:

- `xcodes`, `duti`, `xcodegen`, `swiftlint`: macOS-only.
- `proton-drive`: Proton has no Linux client, and nixpkgs has none.
- `minio-mc`: nixpkgs removed `minio-client` (abandoned upstream). `awscli2`
  talks to the same S3 API.
- `python@3.12`: it would put 3.12 ahead of the system `python3` (3.14) on
  `deck`'s `PATH`. `uv python install 3.12` gives a 3.12 when one is needed.

`programs.nix-ld` is on so that what Volta, uv and npm download runs. Those
tools fetch prebuilt, dynamically linked binaries (Node.js releases, Python
builds, native npm modules) that ask for `/lib64/ld-linux-x86-64.so.2`, which
NixOS does not have without it.

### EmuDeck

EmuDeck is not packaged in Nix. It is installed the upstream way, and the
system only provides what it needs:

- `services.flatpak.enable`, plus `flatpak-flathub.service`, which adds the
  Flathub remote at boot. EmuDeck installs most emulators as user Flatpaks.
- `programs.appimage` with `binfmt`, so the EmuDeck app, ES-DE, Steam ROM
  Manager and the AppImage emulators in `~/Applications` run directly.
- `jq`, `rsync`, `unzip`, `p7zip`, `zenity`, `xdg-utils`, `wget`: the tools
  EmuDeck's backend scripts call.
- "Return to Gaming Mode" on the desktop and in the app menu runs
  `steamosctl switch-to-game-mode`, the same switch SteamOS uses, so desktop
  mode goes back to Gaming Mode without logging out by hand.
- `lsb-release`: `appimage-run` gives the AppImage a private `/etc` that does
  not include `/etc/lsb-release`, and EmuDeck's Electron main process reads the
  distro name with `lsb_release -a`. Without the package the lookup fails and
  the app crashes at startup with `Cannot read properties of undefined
  (reading 'distributorID')`.

The data lives on the SD card at `/run/media/deck/SD Card 512GB/Emulation`
(`roms`, `bios`, `saves`, `storage`, `tools`), the same path SteamOS used, so
the existing ROMs, BIOS files and saves are picked up as they are.
`~/.config/EmuDeck` and `~/Applications` are on the NVMe and were rebuilt
after the reinstall.

EmuDeck's backend writes `storagePath` into `settings.sh` without quotes. A
path with spaces breaks every path variable, so `settings.json` stores it
with the quotes included: `"\"/run/media/deck/SD Card 512GB\""`. The EmuDeck
app rewrites `settings.json` when it runs, so check this after using it.

### Frame generation (lsfg-vk)

`lsfg-vk` (2.0) is in `home.packages`; its Vulkan layer manifest lands in
`/etc/profiles/per-user/deck/share/vulkan/implicit_layer.d`, which is on
Steam's `XDG_DATA_DIRS`, so Proton games pick it up in both Gaming Mode and
desktop mode. The layer is global but does nothing unless a profile in
`~/.config/lsfg-vk/conf.toml` matches the running executable.

- It needs Lossless Scaling (Steam app 993090) installed **on the `lsfg-vk`
  beta branch** (Properties → Betas). That branch ships
  `Lossless Scaling/lsfg-vk.dll`, which lsfg-vk finds by itself; the default
  branch only has `Lossless.dll`, which 2.0 does not load.
- `conf.toml` comes from `xdg.configFile`, so it is a read-only store symlink:
  change profiles here, not in `lsfg-vk-ui`.
- The "2x quality" profile (2x frame generation, full flow scale, quality
  model) has an empty `active_in`, so it never turns on by itself; lsfg-vk
  requires at least one profile. Enable it for one game with the launch option
  `LSFGVK_PROFILE="2x quality" %command%`, and cap that game at half the
  target in its own graphics menu. A gamescope/Steam frame limit would cap the
  generated frames too.
- The Resident Evil games run at a native 60 FPS without frame generation
  (input latency matters more there), tuned through their own graphics
  settings.
- `lsfg-vk-cli validate` checks the config; `lsfg-vk-cli healthcheck` checks
  the install.

### Disk layout

`disk-config.nix` (disko via clan) **wipes the whole NVMe**, addressed by its
stable by-id path: a 1 GiB ESP on `/boot` and ext4 on `/`. The SteamOS A/B
partitions, `/home` and the Steam library are destroyed.

## Installing NixOS

`install.sh` does the whole install from the NixOS installer. It checks that it
is on the right machine (the NVMe by-id path) and has network, and asks you to
type `ERASE`. It then formats the disk with disko (the version pinned in
`flake.lock`) and runs `nixos-install`. The build directory is on the new disk
(`TMPDIR=/mnt/tmp`) because the neptune kernel compile does not fit in the
installer's RAM-backed `/tmp`. Last, it sets `deck`'s password and copies the
repo to `/home/deck/infra.msdqn.dev`.

`system.stateVersion` is `26.11` here, not the `25.05` from `profiles/base.nix`:
the machine was installed fresh on 26.11.

### Before

1. No backup was taken: the owner decided the data on the NVMe was not worth
   keeping, and games are downloaded again. The SD card (`SD Card 512GB`:
   `Emulation`, `Games`, a Steam library) is never touched by disko.
2. Copy the NixOS minimal ISO onto the Ventoy stick
   (`nixos-minimal-27.05pre…-x86_64-linux.iso`, checksum checked). The
   installer's NixOS version does not matter: `nixos-install --flake` builds
   with this repo's `nixpkgs`.
3. Secure Boot must be off (it is: SteamOS needs it off too).

### Install

1. With the USB stick plugged in, run `systemctl reboot --firmware-setup` from
   SteamOS. In the firmware setup, boot from the USB stick (the boot manager
   or boot order page). In Ventoy, pick the NixOS ISO and boot it in normal
   mode.
2. Connect to Wi-Fi with `sudo nmtui`.
3. Run:

   ```sh
   git clone https://github.com/maulanasdqn/infra.msdqn.dev
   sudo infra.msdqn.dev/hosts/workstation/legion-go-s/install.sh
   ```

   Expect 4.2 GiB of downloads and about an hour of compiling (the kernel,
   gamescope, inputplumber, mangohud). Keep the device on its charger.
4. When it finishes, unplug the stick and `reboot`. It boots into Steam Game
   Mode.

### Remote install from another machine

The session that prepared this install runs on the device itself and stops
when it reboots into the installer. The install can be driven over SSH from
any other machine instead:

1. On the installer: `sudo nmtui` for Wi-Fi, `sudo passwd` to give root a
   password (the installer's sshd allows root password login), `ip -4 a` for
   the address. On the same LAN, use that address. With only Tailscale in
   common:

   ```sh
   sudo nix-shell -p tailscale --run 'tailscaled --tun=userspace-networking --state=mem: & sleep 3; tailscale up --ssh --hostname legion-go-s-installer'
   ```

2. From the other machine:

   ```sh
   ssh root@<address> 'git clone https://github.com/maulanasdqn/infra.msdqn.dev /root/infra'
   ssh root@<address> 'systemd-run --unit legion-install -E INSTALL_CONFIRM=ERASE -E HOME=/root -E PATH=/run/wrappers/bin:/run/current-system/sw/bin /root/infra/hosts/workstation/legion-go-s/install.sh'
   ssh root@<address> 'journalctl -fu legion-install'
   ```

   `systemd-run` keeps the install going if SSH drops. Watch it with
   `journalctl -u legion-install` and `systemctl status legion-install`.
   Without a terminal the script skips the `deck` password. Set it after
   the first boot with `sudo passwd deck`. sudo needs no password and Game
   Mode logs in by itself.
3. When the unit has finished successfully: `ssh root@<address> reboot`. Ask
   the person at the device to unplug the USB stick first.

### After the first boot

1. Log in to Steam. Game Mode → Settings → Storage: the SD card library is
   picked up again.
2. Reconnect Wi-Fi and re-pair Bluetooth devices. Nothing was restored from
   SteamOS.
3. `sudo tailscale up --ssh --hostname=legion-go-s --operator=deck`, then
   approve the login URL.
4. From then on: `clan machines update legion-go-s`, or on the device
   `sudo nixos-rebuild switch --flake ~/infra.msdqn.dev#legion-go-s`.

## Verified on hardware

Tested by the owner on the device. Everything below works as it did on SteamOS:

- **Boot** straight into Game Mode, with the silent Plymouth splash.
- **Controller.** The built-in gamepad in Game Mode and on the desktop
  (InputPlumber), and Bluetooth controllers through Steam Input, in the order
  Steam gives them.
- **Display orientation** in gamescope and in Plasma.
- **TDP and performance controls** from the Steam quick-access menu
  (`steamos-manager`), and the maximum power service.
- **Suspend and resume** from the power button.
- **Wi-Fi and Bluetooth** on the MT7922 with the neptune kernel.
- **Switching modes.** "Switch to Desktop" in Steam, and "Return to Gaming
  Mode" back from Plasma.
- **Decky**, EmuDeck with Steam ROM Manager, and native AppImages such as
  SpartanPort added to Steam as non-Steam games.
