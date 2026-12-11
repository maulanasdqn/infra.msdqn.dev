# Hyprland

Wayland compositor config for the Linux workstations.

| File | Role |
|---|---|
| `default.nix` | Compositor, keybinds, rules |
| `theme.nix` | Colours and wallpaper |
| `hypridle.nix` | Idle behaviour |

## Only with `enableTilingWM`

`modules/home/nixos.nix` imports this directory on every workstation, so each
file wraps its `home-manager.users.${username}` block in
`lib.mkIf enableTilingWM`. An import list cannot test the flag: it reaches the
modules through `_module.args`, and using it in `imports` recurses forever.
Without the gate a KDE host would get the Hyprland config, eww and wofi, and
`theme.nix`'s GTK theme, `GTK_THEME` and Qt-follows-GTK settings would override
Plasma's own.

## Caffeine toggle

`hypridle` is the only thing driving auto-lock, DPMS-off and suspend, so
stopping the service means the screen never locks or sleeps on idle. That is
exactly what the caffeine toggle does — flip a "never lock/sleep" mode on or
off by starting/stopping `hypridle`.

Manual locking is unaffected: `$mod+X` (hyprlock) and the lid switch still work.

## Wallpaper

`theme.nix` has a commented-out `home.file` entry for
`~/.config/hypr/wallpaper.jpg`. **TODO:** add `wallpaper.jpg` to the repo root
to enable it.

## GTK theme

`rose-pine-gtk-theme` was dropped from nixpkgs along with `gtk-engine-murrine`
(GTK2). `adw-gtk3-dark` is the maintained stand-in for GTK apps.

rose-pine is still used everywhere else it survives — icons, Kvantum/Qt, and the
editors — so the palette stays consistent despite the GTK swap.
