# Mac mini Mrscraper

Apple M4 Mac mini, 10 cores (4P + 6E), 16 GB. The always-on Mac, reached over
Tailscale as `mac-m4`.

It used to be shared with a second account and ran with
`enableAggressiveTweaks = false`. That account is gone (only `ms` exists as of
2026-12-10), so the flag is now **true** like on every other Mac: Homebrew
`cleanup = "zap"`, the performance daemons, the background-agent override and
the Caps Lock ⇄ Escape remap all apply here too. See `../README.md`.

## Host-only casks

`homebrew.casks` here is **merged** with the shared list in
`../../../modules/darwin/homebrew/default.nix`; nix-darwin concatenates list
options across modules, so nothing has to be repeated. Anything declared in
this file installs on the Mac mini only.

Microsoft Edge is the one entry. Under `cleanup = "zap"`, removing it from this
file uninstalls it **with its data** on the next switch.

Nothing in the darwin config pins a default browser, so adding a browser here
does not change which one opens links.

## Nix fetches over HTTP/1.1

`determinateNix.customSettings.http2 = false` because nix's HTTP/2 fetcher
wedges on this machine. The symptom is a download that never finishes and never
errors: the process sits at 0% CPU with its sockets in `CLOSED`, holding the
build open indefinitely. It is not bandwidth and not the remote — a path nix had
been "copying" for ten minutes fetched by hand with `curl` in 0.07 s.

`stalled-download-timeout` does not rescue it. That timer only covers a transfer
that has started and then goes quiet, so a connection stuck in this state is
never abandoned and the build hangs until killed.

The cost is losing HTTP/2 multiplexing, so large fetches open more connections.
That is the cheaper side of the trade against a build that stops dead. It merges
with the shared settings in `../../../modules/nix.nix`. Drop it once the fetcher
is fixed upstream.

## Never sleeps

The shared `power.sleep` already sets the computer and disk timers to never.
The `pmset-never-sleep` launchd daemon re-applies the rest at boot —
`disablesleep`, `standby`, `autopoweroff`, `hibernatemode` and `powernap` —
which nix-darwin has no options for.

## Display never sleeps, so it never auto-locks

The display and screen saver are disabled too: `power.sleep.display = "never"`
and the screen saver's `idleTime` (seconds, per-host defaults domain
`com.apple.screensaver`, written through home-manager's
`targets.darwin.currentHostDefaults`) is `0`, which means never.

The shared value is `display = 10`, so this host overrides it with `mkForce`.
The shared `pmset-performance` daemon reads the same option for its AC
`displaysleep` (`"never"` becomes `0`), so it does not put the 10-minute timer
back at boot.

Both used to be 30 minutes, and they were the only thing that locked this Mac.
The lock comes from macOS's "require password after screen saver begins or
display is turned off" setting (`immediate` here, set by hand in System
Settings → Lock Screen, since `system.defaults.screensaver.askForPassword*` is
ignored on modern macOS). With neither timer running, that trigger never fires:
the Mac stays unlocked until someone locks it (⌃⌘Q) or puts it to sleep. To
bring idle locking back, set both timers to a number of minutes / seconds
again.
