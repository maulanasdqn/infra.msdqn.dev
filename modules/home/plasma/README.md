# plasma

Home-manager modules for computers that run KDE Plasma 6 (`screenshot.nix`,
`keyboard.nix`): the Legion Go S's
desktop mode (`hosts/workstation/legion-go-s/home.nix`) and `vivobook`
(`hosts/workstation/vivobook/default.nix`). They are plain home-manager
modules, imported per host rather than from `shared.nix`, because the Macs,
the phones, WSL and Hyprland machines have no Plasma.

## `screenshot.nix`

Binds Super+Shift+4 to
`spectacle --region --background --copy-image --nonotify`: drag a rectangle,
the image goes to the clipboard, and Spectacle's window never opens. The
image stays on the clipboard after Spectacle exits, because Plasma's clipboard
(Klipper, in plasmashell) takes it over.

The command lives in the hidden `screenshot-region.desktop` entry. In Plasma 6
kglobalaccel runs inside KWin, so the binding is set twice: as the entry's
`X-KDE-Shortcuts` default, and as `[services][screenshot-region.desktop]` in
`kglobalshortcutsrc`, written by a home-manager activation step (that file is
Plasma's own and changes at runtime, so it is edited, not linked). KWin reads
both at session start, so a new binding takes effect at the next Plasma login;
a session that was already running when the switch happened does not see it.

The binding is listed twice, as `Meta+Shift+4` and `Meta+$`. On a US layout
Shift+4 produces `$`, and depending on how KWin resolves the key it matches
one form or the other; `kglobalshortcutsrc` separates the two with a tab, the
desktop entry with a comma.

## `keyboard.nix`

Swaps Caps Lock and Escape (XKB option `caps:swapescape`) in the Plasma
session. Like `kglobalshortcutsrc`, `kxkbrc` is Plasma's own file and System
Settings rewrites it, so a home-manager activation step sets `Options` and
`ResetOldOptions` in its `[Layout]` group with `kwriteconfig6` instead of
linking the file. It then sends the `org.kde.keyboard.reloadConfig` signal
that the Keyboard settings page sends, so a running KWin applies the swap at
once. Without a session bus (no one logged in) the signal fails and is
ignored; KWin reads `kxkbrc` when the next session starts.

It covers Plasma only. The Legion Go S's Game Mode (gamescope) does not read
`kxkbrc`, and Hyprland machines use their own `kb_options` in
`modules/home/hyprland`.
