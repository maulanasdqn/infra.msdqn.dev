# legion-go-s — Lenovo Legion Go S (83L3, Ryzen Z2 Go)

A Lenovo Legion Go S, model `83L3` ("Legion Go S 8ARP1"): Ryzen Z2 Go, Radeon
680M (Rembrandt, `1002:1681`), MediaTek MT7922 Wi-Fi, SK hynix 512 GB NVMe. It
ships with SteamOS, which names it `steamdeck`. It is **not** a Steam Deck. That
matters for Jovian, see below.

The directory serves two configurations from one user environment:

| File | Used by | What |
|---|---|---|
| `home.nix` | both | The `deck` user: `modules/home/shared.nix`, the home config of every computer, plus the Game Mode shortcut and lsfg-vk |
| `steamos.nix` | `homeConfigurations.legion-go-s` | Standalone home-manager on the current SteamOS install |
| `default.nix`, `hardware.nix`, `disk-config.nix` | `nixosConfigurations.legion-go-s` (clan machine) | Full NixOS + Jovian, replacing SteamOS |
| `apps.nix` | `nixosConfigurations.legion-go-s` | The same apps as the Macs (`modules/nixos/mac-apps.nix`) plus what this device needs for them |

The device runs the NixOS configuration. SteamOS is gone from the NVMe.

## Status (2026-12-06)

NixOS + Jovian is installed and in daily use, and the owner has tested it on the
hardware: it works the same as SteamOS did. See "Verified on hardware" for the
list. `steamos.nix` is kept only for reinstalling SteamOS with Nix on top.

## NixOS + Jovian

Jovian is copied into `jovian/` here, not used as a flake input, and cut
down to what this device uses (no Steam Deck support). See its README.

- `jovian.steam.enable` + `autoStart` boots straight into Game Mode as `deck`.
  "Switch to Desktop" in Steam starts the `plasma` session.
- `kde-baloo` runs with `QT_QPA_PLATFORM=offscreen`. The Baloo indexer can
  start before the Plasma session exports `WAYLAND_DISPLAY`/`DISPLAY` to the
  systemd user manager (Game Mode → Desktop switching makes this common). Its
  `baloo_file_extractor` children then abort in `QGuiApplication` with "no Qt
  platform plugin could be initialized", once per file, filling coredumpctl.
  Extraction needs no display, so offscreen avoids it. The override uses
  `overrideStrategy = "asDropin"`: the unit ships via the Plasma profile, not
  `systemd.packages`, so without it NixOS writes a whole replacement unit with
  no `ExecStart` and systemd rejects it as a bad setting.
- `jovian.decky-loader.enable` provides Decky plugins.
- **Silent boot.** Plymouth with the `bgrt` theme keeps the Lenovo firmware
  logo on screen from power-on, with a spinner, until Steam starts.
  `jovian.steam.updater.splash = "bgrt"` makes Steam's own loading screen show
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
`herdr-core`) come from `modules/nixos/mac-apps.nix` through `apps.nix`. The
app's first start turns on linger for `deck` so the core keeps running
between logins. OpenCode (`opencode`) comes from `dev.nix` and `claude-code`
from `cli.nix`. The `~/.opencode/bin` entry in `steamos.nix` is only for a
copy from its curl installer on SteamOS; nothing is installed there on NixOS.

To reach the laptop from the Herdr app here, add the machine `vivobook`
(Settings → Machines). `modules/home/ssh` declares that SSH alias, which points at
`ms@vivobook.tail17c1ab.ts.net`. The laptop runs NixOS with Tailscale SSH, so
no key is installed for `deck`; `StrictHostKeyChecking accept-new` lets Herdr
connect non-interactively the first time. Until the 2026-12-11 reinstall the
alias was `skylalaptop`, the Windows install, reached through Windows OpenSSH
with `deck`'s own key.

### Same apps as the Macs (`apps.nix`)

Since 2026-12-10 the device installs what the Macs install, from nixpkgs.
The app list itself is `modules/nixos/mac-apps.nix`, shared with the Vivobook;
`apps.nix` adds what that module leaves to the host:

- `modules/nixos/mac-apps.nix`: `glab` and `clan-cli`, the Homebrew
  equivalents below, and the USB serial rules for the embedded tools. The
  Macs' dev tool list (`awscli2`, `kubectl`, `go`, `rustup`, `volta`,
  `google-cloud-sdk`, …) comes from `modules/home/shared.nix` through
  `home.nix`.
- `modules/darwin/android.nix`: Android SDK (platforms 34 and 35, NDK 27.2),
  JDK 17, Gradle, Kotlin and scrcpy, with `ANDROID_HOME` and `JAVA_HOME`.
- The three Nerd Fonts from `modules/darwin/fonts`, nix-ld and Docker, which
  the workstations get from `profiles/workstation.nix` instead.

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
| Colima and the Docker CLI (`modules/home/docker`) | `virtualisation.docker` with `enableOnBoot = false`. The daemon is socket-activated: it starts on the first `docker` command, not at boot. `deck` is in the `docker` group. |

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

`apps.nix` is imported only from `default.nix`. `steamos.nix` does not see it,
so the SteamOS config has none of the GUI apps.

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

## SteamOS mode (`steamos.nix`)

Not in use: the device now runs NixOS. This is how home-manager ran on SteamOS
before the switch, kept in case SteamOS is ever reinstalled.

### Where the store lives

SteamOS 3.5+ ships an empty `/nix` mountpoint and bind-mounts it from
`/home/.steamos/offload/nix` (`nix.mount`). The store lives on the `/home`
partition and survives OS updates.

`/home` was 98% full (12 GB free) when this host was added, so `home.nix`
was kept lean and did not import `modules/home/packages/cli.nix`. Since
2026-12-11 it imports the shared home config with `cli.nix` and `dev.nix`,
several GB more (the Rust toolchain, Go, ffmpeg, imagemagick, docker
tooling, the cloud CLIs). If SteamOS is ever reinstalled, check the free
space on `/home` before the first switch. `nix.gc` runs weekly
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
- git comes from `modules/home/git/hm.nix` through `shared.nix`. It was
  configured inline here until 2026-12-11, because the `default.nix` wrapper
  sets `home-manager.users.<name>` and cannot be imported into a standalone
  config.
- `build-system` is `mkForce`d because the shared zsh aliases point it at
  nix-darwin.
- Splitting the original single file into `home.nix` and `steamos.nix` changed
  only the order of entries in the `home-manager-path` buildEnv. A diff of the
  built profile against the active generation showed identical contents.
