# NixOS modules

Shared modules for the NixOS hosts (workstations and VPS).

| File | Purpose |
|---|---|
| `performance.nix` | Workstation performance tuning |
| `sops.nix` | Secret management via sops-nix |
| `mac-apps.nix` | The Macs' app set from nixpkgs, for Linux computers |
| `android.nix` | Android SDK with the emulator, `android-tools` and `scrcpy`, for the workstations |

## mac-apps.nix

Gives a NixOS host the apps every Mac has: `glab` and `clan-cli`, the Pritunl
client with its root daemon, and the nixpkgs equivalent of each Homebrew
formula and cask in `../darwin/homebrew`, including Helium, the Herdr app,
Microsoft Edge, Android Studio and Raspberry Pi Imager. Imported by
`profiles/desktop.nix`, so the Vivobook, the PC and the Legion Go S all have
it. The mapping from Homebrew names,
and what has no Linux equivalent, is in
`hosts/workstation/legion-go-s/README.md`. The CLI and dev tools are not
here: every computer gets them from `../home/shared.nix`.

PHP and the PostgreSQL client come from `../home/laravel` (PHP 8.3 with the
Laravel extensions, `postgresql_17`), as on the Macs. A plain `php83` here
would collide with that PHP in the home profile, so it was dropped on
2026-12-11.

It also opens USB serial adapters (Espressif `303a`, Silicon Labs `10c4`,
WCH `1a86`) to the user and adds the user to `dialout`, so the embedded tools
in `../home/packages/dev.nix` flash boards without root. These rules were the
Vivobook's alone until 2026-12-11.

It leaves fonts, nix-ld and Docker to `profiles/desktop.nix`, and the Android
SDK to each device type: the workstations use `android.nix` here, with the
emulator and system images, and the Legion Go S the Macs' lighter
`../darwin/android.nix`. Pritunl's service is also declared
by the workstation profile; on the workstations both definitions apply, which
is harmless (same package, same `wantedBy`).

`../home/packages/dev.nix` adds `rustup` when `enableRust` is true, and
`../home/packages/cli.nix` then leaves out nixpkgs' Rust toolchain, whose
`cargo` and `rustc` would collide with rustup's proxies. Since 2026-12-11 the
workstations get the configured `enableRust`, like the Macs and the Legion Go
S; it now comes from the shared `args` in `lib/default.nix`. Before that their
argument set forced `false`, and the workstations used nixpkgs' toolchain.

## performance.nix

Workstation tuning. **The CPU governor is deliberately left alone.**

The laptop uses `amd-pstate-epp` in "active" mode with the
`balance_performance` energy-performance preference, which is already the
recommended setup for Zen3 laptops. Pinning the governor to `performance` on a
laptop just raises temperature and fan noise and ends up throttling — a net
loss. Do not "fix" this.

## sops.nix

Secrets are decrypted with an age key derived from the machine's **SSH host
key**, so a freshly-installed host can decrypt without manual key distribution.
The module ensures root's `.ssh` directory exists and generates the age key
from the host key at the expected location.

Declared secrets include the personal website environment, a GitHub SSH private
key, and the RAG server environment (`OPENAI_API_KEY`). `rclone_config` is also
declared here, which is why removing the VPS backup modules did not orphan it.
