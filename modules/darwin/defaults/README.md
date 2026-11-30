# macOS defaults

`system.defaults` and related global settings.

| File | Scope |
|---|---|
| `global.nix` | UI/UX defaults applied everywhere |
| `dock.nix` | Dock layout |
| `performance.nix` | Whole-machine performance daemons — single-owner only |

`performance.nix` is imported unconditionally; its daemons are gated by
`enableAggressiveTweaks` *inside* the module, because a module argument cannot
drive an `imports` list.

## global.nix

Kills window open/close animations and prevents macOS from throttling or
suspending background apps.

### Liquid Glass (macOS 26)

`reduceMotion`-adjacent glass tuning: the writable global key reduces the glass
blur/diffusion amount, `0` being minimal.

The real Liquid Glass killer is **Accessibility → "Reduce transparency"**
(domain `com.apple.universalaccess`). That domain is TCC/SIP-protected and
cannot be written declaratively — it must be toggled by hand in System Settings.
The writable key here is the closest declarative approximation.

### Heavy user agents

With `enableAggressiveTweaks`, a login agent runs `launchctl disable` on
background user agents that burn CPU without being used here: Game Center
(`gamed`, `gamecontrolleragentd`), Screen Time / parental controls, photo and
media analysis, `knowledgeconstructiond`, `suggestd`, `tipsd`, the entire Siri
background stack (`parsecd`, `parsec-fbf`, `siriactionsd`, `siriknowledged`,
`siriinferenced`, `sirittsd`, `siri.context.service`, `siriappintentsd`),
iCloud photo processing (`cloudphotod`), contextual data collection
(`knowledge-agent`), Apple diagnostics (`diagnostics_agent`,
`diagnosticextensionsd`, `ReportCrash`), and hearing accessibility
(`accessibility.heard`). Errors are discarded because some labels do not exist
on every macOS release.

## Stock desktop: Dock and menu bar

There is no tiling window manager or custom status bar. AeroSpace and
SketchyBar were removed, so the stock menu bar and Dock are back.

`_HIHideMenuBar` is set to `false`, not deleted. nix-darwin never resets a
key it stops managing, so dropping the line would leave the menu bar hidden.
`dock.nix` does the same for the Dock: it sets visible values for `autohide`,
`autohide-delay`, `tilesize` and `static-only`, which the old setup used to
hide the Dock. `persistent-apps` is not managed, so pin Dock apps by hand.

## performance.nix

Single-owner machines only. Disables Spotlight and Time Machine on **all**
volumes, applies kernel/network sysctl tuning (file-descriptor limits, a 4096
listen backlog, 8 MiB max socket buffer, SysV shared memory, no delayed ACK,
1 MiB TCP buffers, 64 KiB max UDP datagram, short MSL and window scaling),
sets `pmset` for maximum performance — never sleeps on AC, no disk sleep, no
wake-on-LAN on battery, and schedules a weekly storage cleanup every Sunday at
03:00.
