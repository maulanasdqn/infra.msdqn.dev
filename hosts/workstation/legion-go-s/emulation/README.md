# Emulation

The emulators, ES-DE, Steam ROM Manager and their settings. It replaced EmuDeck
on 2026-12-14, and the settings started as a copy of the ones EmuDeck had
written.

| File | What |
|---|---|
| `packages.nix` | The emulators, the launcher scripts and the ES-DE theme |
| `default.nix` | Installs them, and lists which settings file goes where |
| `config/` | The settings. `@emulation@` and `@home@` are filled in when they are applied |
| `apply-config.py` | Merges `config/` into the files the emulators own |

## Not in Nix

ROMs, BIOS files, console keys, firmware and saves stay on the SD card in
`/run/media/deck/SD Card 512GB/Emulation`, or in the emulator's own folder.
**Never commit any of them, or a login token.** Per-game settings made in an
emulator also stay outside this repo.

## How settings are applied

Emulators rewrite their config files while they run, so the files cannot be
read-only links into the store. Home Manager's activation runs
`apply-config.py` at every switch and every boot. It writes the keys listed in
`config/` and leaves all other keys alone.

So a change made in an emulator's menu to a key that is in `config/` is undone
at the next boot. To keep it, change it in `config/` and switch.

At boot the SD card is mounted after that activation, so the folders and links
on the card are handled by `emulation-links.service`, which runs each time the
card is mounted.

RetroArch is different: `config/retroarch.json` goes through the nixpkgs wrapper
(`--appendconfig`), and the per-core overrides in `config/retroarch/` are links.
Saving the configuration from its menu is off.
nixpkgs does not build RetroArch's CPU video filters, which some overrides use,
so `packages.nix` builds them from the same source.

## Launchers

Steam shortcuts, ES-DE and Steam ROM Manager all start games through
`Emulation/tools/launchers/<emulator>.sh` on the SD card. That folder is a link
to `/run/current-system/sw/share/emulation/launchers`. **Keep those paths and
names**: Steam derives a shortcut's ID, and so its artwork and controller
layout, from the path.

- The `retroarch` launcher takes only the file name of the `-L` core and looks
  it up in the Nix RetroArch. The existing shortcuts still name the old Flatpak
  core path, and `config/srm-settings.json` keeps that path for the same reason.
- `LD_LIBRARY_PATH` is unset, because Steam points it at its own runtime.

## Eden

Eden is the Switch emulator. `~/.local/share/eden` is a link to
`Emulation/storage/eden` on the SD card, which holds its saves, keys, firmware
and updates. `ryujinx.sh` also starts Eden: the Steam shortcuts made by EmuDeck
for Ryujinx call that name, and it translates their `--fullscreen <game>`.

## PlayStation 1

RetroArch's Beetle PSX HW runs the PS1 games. DuckStation does not start on
this machine: its official AppImage, packaged or not, stops at an error dialog
without text (tested 2026-12-14), and nixpkgs dropped it at its author's
request. SwanStation crashes in its Vulkan renderer. `duckstation.sh` is kept,
because Steam shortcuts and ES-DE call it, and starts Beetle PSX HW.

## shadPS4

Its settings are not declared here. Version 0.21 replaced the settings format
EmuDeck wrote, and offers to convert the old file at first start.

## Pinned upstream builds

| Emulator | Why not nixpkgs |
|---|---|
| PCSX2 2.9.217 | nixpkgs has 2.8.2, which cannot load save states from 2.9 |
| RPCS3 0.0.43-20376 | not in the binary cache, so each nixpkgs bump would compile it. Its AppImage is a DwarFS image, which `appimageTools` cannot unpack, hence `dwarfsextract` |

Both AppImages bring their own Qt. NixOS points `QT_PLUGIN_PATH` at the
system's Qt, whose plugins they cannot load, so the wrapper unsets it. Without
that they exit with a misleading message about `xcb-cursor`.

A PCSX2 update can make existing save states unreadable. Memory cards are safe.
Save to a memory card before updating it.
