# vivobook — Asus Vivobook laptop

NixOS workstation. Asus Vivobook 14 `M1405YA`: Ryzen 7 7730U, 40 GB RAM,
512 GB NVMe (`V-GEN06SM21AR512MTNVME`), Intel AX210 Wi-Fi. On the tailnet it
was `skylalaptop` while it ran Windows.

| File | What |
|---|---|
| `default.nix` | Host config: GNOME, embedded dev tooling, the Mac app set |
| `hardware.nix` | Kernel modules and parameters |
| `disk-config.nix` | disko layout; `install.sh` formats the disk from it |
| `install.sh` | Wipes the NVMe and installs this host from the NixOS installer |

## FnLock default

The top row acts as media/action keys (volume, brightness, …) **without**
holding Fn; Fn is then needed for F1–F12.

`asus_wmi`'s `fnlock_default` defaults to `Y` (F-keys primary), so it is set to
`0` to make the printed media functions primary instead. Runtime toggle is
**Fn+Esc**.

## GNOME extensions

This is the only GNOME host in the repo — everything else runs Hyprland, so
`programs.hyprland.enable` is forced off here and the desktop config lives in
this file rather than in a shared module.

Caffeine (`caffeine@patapon.info`) keeps the screen awake on demand from a
panel toggle. A GNOME extension needs **two** things and neither implies the
other:

- the package in `environment.systemPackages`, which puts it under
  `/run/current-system/sw/share/gnome-shell/extensions/` where gnome-shell
  looks for it;
- its UUID listed in `org/gnome/shell` `enabled-extensions` via dconf, which is
  what actually switches it on.

`disable-user-extensions = false` is set alongside it because that single key
mutes every extension at once regardless of the enabled list, and GNOME flips
it itself after a shell crash.

Adding another extension means appending its UUID to the same
`enabled-extensions` list — declaring a second `org/gnome/shell` block would
clash rather than merge. Read the UUID off the package instead of guessing it:

```sh
nix eval --raw ".#nixosConfigurations.vivobook.pkgs.gnomeExtensions.<name>.extensionUuid"
```

Extensions are pinned to the GNOME release in nixpkgs (currently gnome-shell
50), so a version an extension does not support yet makes it silently fail to
load rather than error at build time.

## Do not re-add the ACPI OSI override

An `acpi_osi="Windows 2020"` kernel parameter was removed. It changed Asus DSDT
device enumeration and **hung early boot** at *"Starting Virtual Console"*. If
you are tempted to add it for some ACPI quirk, expect an unbootable machine.

## Performance

Governor tuning is deliberately left alone — see
`../../../modules/nixos/README.md`. This machine uses `amd-pstate-epp` in active
mode with `balance_performance`, which is already correct for Zen3 laptops.

## Same apps as the Macs

`../../../modules/nixos/mac-apps.nix` gives this machine the Macs' app set,
like the Legion Go S. The workstation profile already brings fonts, nix-ld,
Docker and the Android SDK (with the emulator), so the module adds only the
dev tools and the Homebrew equivalents. Rust stays nixpkgs' toolchain from
`cli.nix` rather than `rustup`; see `../../../modules/nixos/README.md`.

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
`../../legion-go-s/README.md` ("Remote install from another machine"), with
this host's script path. After the first boot:
`sudo tailscale up --ssh --hostname=vivobook --operator=ms`.
