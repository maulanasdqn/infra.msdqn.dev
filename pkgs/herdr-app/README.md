# herdr-app

The Herdr desktop app for Linux, packaged from the prebuilt release tarball
(`releases.herdr.dev/app/<version>/herdr-app-linux-x86_64.tar.gz`), together
with `herdr-core`, the background core the app talks to. Like upstream's core
installer, `hc` is a symlink to `herdr-core`, the name its docs and messages use. The macOS app
comes from the Homebrew cask `herdr-app` instead; see `modules/home/herdr`.

Upstream's `install.sh` drops both into `~/.local`. Here they come from the Nix
store, so `version_check`-style self-updates are not used: bump `appVersion`,
`coreVersion` and both `sha256` values from
`releases.herdr.dev/app/latest.json` and `releases.herdr.dev/core/latest.json`.
The app needs `core_min` from the app manifest or newer.

## Libraries

`herdr-app` links `libxcb` and `libxkbcommon` and loads Vulkan, EGL and
Wayland with `dlopen`, which `autoPatchelfHook` cannot see. The wrapper puts
`vulkan-loader`, `libGL`, `wayland`, `libxkbcommon` and `libxcb` on
`LD_LIBRARY_PATH`, and `$out/bin` on `PATH` so the app finds `herdr-core`.
`herdr-core` is a static binary and needs no patching.

The `.desktop` entry is written with the same fields as upstream's installer,
with `Exec` pointing at the store path.
