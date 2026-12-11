# hosts/workstation/legion-go-s/jovian

The parts of
[Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) that the
Legion Go S uses, owned by this repo: the Steam "Game Mode" session
(gamescope + Steam), Valve's `neptune` kernel, SteamOS defaults and Decky
Loader. It is **not** a flake input: `flake.nix` imports `./modules`
directly, so every line is ours to change. Until 2026-12-11 it was a full copy
of upstream in `vendor/jovian`, Steam Deck support included; see "Pruned to
the Legion Go S" below.

| | |
|---|---|
| Upstream commit | `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (2026-10-22) |
| Licence | MIT — `COPYING` must stay alongside the code |
| Used by | `hosts/workstation/legion-go-s` (only) |

## Why this commit

It is the last upstream commit tested against nixpkgs of 2026-10-16, the same
date as this repo's `nixpkgs` lock. The next upstream commit (`12c2f35`) bumps
to newer nixpkgs, and from `c627ed9` on `modules/default.nix` asserts NixOS
`>= 27.05`, which would force every host in the repo onto a newer nixpkgs.

## What was copied

`overlay.nix`, `modules/`, `pkgs/`, `artwork/logo/splash.png` (used by
`modules/steam/updater.nix` for the update splash) and `COPYING`.

Left behind: `flake.nix` (the overlay and module are wired up by our flake),
`support/` (docs site, manifest tooling, test ISO), `docs/`, `.github/`, and the
`docs` attribute of `overlay.nix`, which built the documentation site from
`support/docs`, `docs/`, `README.md` and `CONTRIBUTING.md`.

## How the port was proven inert

Done in three steps, each compared against a baseline taken with upstream as a
flake input at the same commit:

1. **Verbatim copy**, flake switched from `jovian-upstream.nixosModules.default`
   to `./hosts/workstation/legion-go-s/jovian/modules`.
2. **Comments removed** per `CLAUDE.md`. A small Nix lexer tracked `"…"`,
   `''…''`, `${…}` (nested), `''$` / `'''` / `''\` escapes, `$${` and primed
   identifiers like `pipewire'`, so `#` inside strings — shell comments in
   `postInstall`, fwupd quirk files, a Ruby shebang — was left alone. The
   result was then run through `nixfmt`.
3. **`docs` attribute removed** from `overlay.nix`.

After every step:

- `nix-instantiate --parse` of each of the 76 `.nix` files produced the same AST
  as the original (steps 1–2; comments and whitespace are not in the AST);
- `nixosConfigurations.legion-go-s…toplevel.drvPath` was identical;
- the `drvPath` of all 43 buildable `jovianPackages.*` was identical, which
  covers packages this host does not use (Steam Deck firmware, fan control, …).

The comments were not discarded: each directory's `README.md` holds the notes
moved out of its `.nix` files, keyed to the code they annotated.

## Pruned to the Legion Go S (2026-12-11)

The copy moved from `vendor/jovian` into this host directory, then everything
the Legion Go S does not use was deleted:

- `modules/devices/` (all of `jovian.devices.steamdeck.*`: controller and
  perf-control udev rules, fan control, BIOS and dock firmware updates,
  gyro DSU, sound, Deck kernel patches and cmdline, X11 rotation). Every one
  of its options was `false` on this host.
- `modules/jovian/workarounds.nix` (`jovian.workarounds.ignoreMissingKernelModules`,
  `false` here).
- The packages nothing here builds: `linux-firmware-holo`, `mesa-radeonsi`,
  `mesa-radv`, `jupiter-fan-control`, `steamdeck-bios-fwupd`,
  `steamdeck-dsp`, `noisetorch-ladspa`, Jovian's `pipewire` and
  `wireplumber`, `kcgroups`, `plasma-foreground-booster`, `sdgyrodsu` and
  `jovian-hardware-survey`.

`mangohud` stays although no store path of it is in the closure:
`pkgs/gamescope-session` takes it from this scope and builds
`mangohud.override { … }`. `galileo-mura`, `jupiter-dock-updater-bin` and
`steamdeck-firmware` stay because `jupiter-hw-support` and steamos-manager
pull them in. The kernel's own `linux` is overridden by the host's
`boot.kernelPatches`, so it is also used through an override.

Proof: the toplevel `drvPath` changed from `bk38q6ai…` to `aygdvfrv…`, and
`nix-diff` traces the whole difference to one line of
`services.udev.extraRules`. The deleted `hw-support.nix` added it whenever
`jovian.hardware.amd.gpu.enableBacklightControl` was on, not only on a Steam
Deck: `chmod a+w` on the brightness files of `i2c-ANX7580A:00`, the Steam
Deck OLED's display bridge. The Legion Go S has no such device
(`/sys/bus/i2c/devices` lists none), so the rule never fired here.

## Updating from upstream

Upstream changes do not arrive on their own. To pull a newer commit:

1. Add upstream back as a temporary input at the new commit, point
   `legion-go-s` at it, and record the toplevel `drvPath`.
2. Diff upstream `old..new` and apply by hand only what touches the files kept
   here (comments go to the README, not the `.nix` file). Keep local changes,
   listed below.
3. Switch back to `./hosts/workstation/legion-go-s/jovian/modules`; the
   `drvPath` must match the one from step 1 except for the local changes and
   the pruned udev rule above.
4. Remove the temporary input and bump the commit in this README.

The jump past `c627ed9` needs `nixpkgs` at 27.05pre or newer for the whole repo.
Since the 2026-12-07 bump the repo's `nixpkgs` is 27.05 (2026-12-01), so that
constraint no longer holds anything back; `20fc34c` now runs on a newer
`nixpkgs` than upstream tested it with, and the `steam.nix` row below is the
only fix that took. That pairing has evaluated but not yet been built or booted
on the device.

## Local changes

Changes on top of upstream `20fc34c`, all from comparing a live SteamOS 3.9.7
install (Holo, `jupiter-hw-support` 3.9.20261028.1) with this tree. Re-apply
them when updating, unless upstream has picked them up.

| File | Change | Why |
|---|---|---|
| `modules/steamos/boot.nix` | `amdgpu.dcdebugmask` `0x20000` → `0x60000` | SteamOS's `/etc/default/grub-steamos` now sets `0x60000`. The added `0x40000` bit turns off the custom backlight brightness curve, which left only 97% of the brightness range usable. |
| `modules/steamos/sysctl.nix` | `kernel.sched_cfs_bandwidth_slice_u` → `…_us` | Upstream typo: the key does not exist, so SteamOS's 3000 µs slice was never applied. |
| `modules/steamos/sysctl.nix` | drop `sched_latency_ns`, `sched_min_granularity_ns`, `sched_wakeup_granularity_ns`, `sched_migration_cost_ns`, `sched_nr_migrate` | None of them exists under EEVDF (kernel ≥ 6.6), and SteamOS's `20-sched.conf` does not set them. `systemd-sysctl` only logged a failure for each. |
| `modules/steamos/sysctl.nix` | add `net.ipv4.tcp_mtu_probing = 1` | SteamOS `20-mtu-probing.conf`. |
| `modules/steamos/sysctl.nix` | THP `enabled=always`, `defrag=madvise`, `shmem_enabled=advise`, MGLRU on (tmpfiles) | The values SteamOS runs with. Set at runtime so they hold whatever the kernel config defaults are. |
| `modules/steamos/bluetooth.nix` | `options btusb reset=1` | Shipped by SteamOS's `bluez` package (`bluetooth-usb.conf`). |
| `modules/steam/steam.nix` | `services.scx` → a hand-written `systemd.services.scx` plus `pkgs.scx.rustscheds` in `environment.systemPackages` | nixpkgs of 2026-12-01 removed the `services.scx` module (it points at `services.scx-loader`, a different daemon). The unit copies what the old module generated — same `ExecStart` with `SCX_SCHEDULER_OVERRIDE`/`SCX_FLAGS_OVERRIDE`, same `sched_ext` condition and start limits — and keeps `wantedBy` empty, so `lavd` stays installed but not started. Upstream made the same move after `20fc34c`; take theirs when updating. |

Not carried over from SteamOS, on purpose:

- `kernel.pid_max = 4194304`: NixOS already sets the same value.
- inotify limits: SteamOS has `max_user_instances = 1024`, and NixOS's own
  default is a higher 524288.
- `fbcon=vc:4-6`, `fsck.mode=auto` and `fsck.repair=preen` on the cmdline: they
  belong to Holo's VT layout and its dracut initrd, and NixOS does fsck itself.

## Notes moved out of `overlay.nix`

Keyed by the line of code they annotated; line numbers are upstream's.

- upstream line 3, at `linux = self.callPackage ./pkgs/linux {`:

  > vendor kernel/firmware

- upstream line 25, at `cecd = self.callPackage ./pkgs/cecd { };`:

  > Steam Machine CEC bits

- upstream line 40, at `gamescope = import ./pkgs/gamescope {`:

  > Steam session parts

- upstream line 57, at `xdg-desktop-portal-gamescope = self.callPackage ./pkgs/xdg-desktop-portal-gamescope { };`:

  > Steam session app integration

- upstream line 62, at `steamos-manager = self.callPackage ./pkgs/steamos-manager { };`:

  > Steam session OS controls glue

- upstream line 66, at `powerbuttond = self.callPackage ./pkgs/powerbuttond { };`:

  > Steam session input device glue

- upstream line 72, at `steamdeck-hw-theme = self.callPackage ./pkgs/jupiter-hw-support/theme.nix { };`:

  > despite being in jupiter-hw-support, these are actually generic

- upstream line 76, at `holo-session-selection = self.callPackage ./pkgs/holo-session-selection/default.nix { };`:

  > session switching glue

- upstream line 79, at `jovian-stubs = self.callPackage ./pkgs/jovian-stubs { };`:

  > stubs for the Steam session in fhsenv

- upstream line 91, at `dmemcg-booster = self.callPackage ./pkgs/dmemcg-booster { };`:

  > desktop VRAM optimizations

