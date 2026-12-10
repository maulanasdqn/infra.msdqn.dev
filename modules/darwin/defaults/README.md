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

**On macOS 27 most of this does nothing while SIP is on.** Checked on
2026-12-07 on both the M2 (27.2.1) and the M5. `launchctl print-disabled`
lists every label as disabled in both the `user/` and `gui/` domains, yet
`photoanalysisd`, `mediaanalysisd`, `cloudphotod`, `siriknowledged` and
`ReportCrash` had been started that same day, weeks after the override was
written. `launchctl bootout gui/$UID/com.apple.tipsd` fails with "Operation
not permitted while System Integrity Protection is engaged". Apple's own agents
in `/System/Library/LaunchAgents` ignore the override. Turning SIP off is not
an option on the JumpCloud-managed MacBook. The agent is kept because it is
harmless and still works for labels that honour the override.

## Stock desktop: Dock and menu bar

There is no tiling window manager or custom status bar. AeroSpace and
SketchyBar were removed, so the stock menu bar and Dock are back.

`_HIHideMenuBar` is set to `false`, not deleted. nix-darwin never resets a
key it stops managing, so dropping the line would leave the menu bar hidden.
`dock.nix` keeps the Dock at the macOS defaults, with two changes: `autohide`
is on and `tilesize` is 48 (the stock 64 is too large on this screen). The old setup turned off the Dock animations and changed the size and
the minimize effect. nix-darwin never resets a key it stops managing, so
`dock.nix` deletes those keys (`launchanim`, `expose-animation-duration`,
`autohide-delay`, `autohide-time-modifier`, `show-recents`, `mineffect`,
`minimize-to-application`, `static-only`) from `com.apple.dock` in
`postActivation` and restarts the Dock. macOS then uses its own defaults for
them. `persistent-apps` is not managed, so pin Dock apps by hand.

## performance.nix

Single-owner machines only. Disables Spotlight and Time Machine on **all**
volumes, applies kernel/network sysctl tuning (file-descriptor limits, a 4096
listen backlog, 8 MiB max socket buffer, SysV shared memory, no delayed ACK,
1 MiB TCP buffers, 64 KiB max UDP datagram, short MSL and window scaling),
sets `pmset` for maximum performance — never sleeps on AC, no disk sleep, no
wake-on-LAN on battery, and schedules a weekly storage cleanup every Monday at
03:00.

The AC `displaysleep` is not hard-coded: it is read from
`config.power.sleep.display` (`"never"` becomes `0`). Both write the same
`pmset` value, and this daemon runs at every boot, so a fixed number here would
undo a host that overrides `power.sleep.display` — the Mac mini, whose display
never sleeps.

The cleanup runs `nix-collect-garbage -d` from
`/nix/var/nix/profiles/default/bin`. Determinate Nix installs it there;
`/run/current-system/sw/bin` does not contain it. `-d` deletes every old
generation, so after the cleanup there is no rollback. This is on purpose. The
`org.nixos.nix-gc` daemon in `modules/nix.nix` keeps its own 30-day policy.
