# Packages

| File | Scope |
|---|---|
| `cli.nix` | Shared CLI toolset, no GUI |
| `dev.nix` | Dev and embedded tools, session variables and `PATH` |

Both are plain home-manager modules. `../shared.nix` imports them for every
computer and phone: the three Macs, the Legion Go S, the Vivobook, the PC and
the Android phones. GUI apps are not here: on
the Macs they are Homebrew casks (`../../darwin/homebrew`), on Linux their
nixpkgs equivalents (`../../nixos/mac-apps.nix`).

Keep `cli.nix` free of anything that needs a display server or compiles heavy
native code — see `../neovim/README.md` for why mobile is sensitive to that.

Until 2026-12-11 the workstations also had `nixos.nix` (Helium, Slack,
Discord, the Herdr app, session variables) and the Macs `darwin.nix` (an
import of `dev.nix`). The apps moved to `../../nixos/mac-apps.nix`, the
variables to `dev.nix` and `../shared.nix`.

## Platform differences inside the lists

- Rust: `cli.nix` installs nixpkgs' `rustc`, `cargo`, `rustfmt`, `clippy` and
  `rust-analyzer` only when `enableRust` is false. With it on, `dev.nix`
  installs `rustup`, whose `cargo` and `rustc` proxies would collide with
  them. `config.local.nix` turns it on, so every computer and phone runs
  rustup. A machine new to rustup needs `rustup default stable` once. On the
  phones this works because nixpkgs' rustup patchelfs every binary it
  downloads to Nix's loader, with no NixOS check.
- Volta is off on the phones (`enableVolta = false`): the Node.js builds it
  downloads ask for `/lib/ld-linux-aarch64.so.1`, which Android and
  Nix-on-Droid do not have, and nothing patches them. `nodejs_22` from
  `cli.nix` is there instead.
- `gcc` is Linux-only: on macOS its `cc` and `c++` wrappers would shadow
  Xcode's clang.
- `dev.nix` adds `xcodes` and `duti` on macOS, and `wl-clipboard`, `xclip`,
  `lsb-release`, `usbutils` and `libgpiod` on Linux. Claude Code and OpenCode
  paste images through `wl-paste` or `xclip`, and tmux copies with `wl-copy`.
- On the Macs `/opt/homebrew/bin` comes before the Nix profiles on `PATH`.
  Where Homebrew also has a tool (`python@3.12`, `postgresql@17`), the
  Homebrew one still runs.

`dev.nix` carries the embedded tools that were the Vivobook's alone until
2026-12-11 (`espflash`, `esptool`, `probe-rs-tools`, `openocd`, `picocom`,
`minicom`, `screen`, `nmap`, `cargo-generate`, `ldproxy`), plus `age`, `sops`,
`gnupg`, `gnumake` and `wireguard-tools`. On Linux, USB serial adapters need
the udev rules and the `dialout` group from `../../nixos/mac-apps.nix`.

`home.sessionPath` puts `~/.local/bin` and `~/go/bin` on every computer's
`PATH`. Go's default `GOPATH` is `~/go`, so `go install` lands there without
setting it; the Vivobook's explicit `GOPATH` was dropped for that reason.

`DISABLE_AUTOUPDATER = "1"` keeps Claude Code under Nix. `cli.nix` installs it
from the `claude-code` flake input, pinned in `flake.lock`. Left to itself,
Claude Code's auto-updater writes a self-updating native copy to
`~/.local/share/claude` with a launcher at `~/.local/bin/claude`. Because
`~/.local/bin` comes before the Nix profiles on `PATH`, that native copy
shadows the pinned one and drifts between machines — on 2026-12-14 the three
Macs ran three different versions this way. The variable stops Claude Code
creating or updating that native copy, so the Nix build is the `claude` that
runs. Update it by bumping the `claude-code` input and rebuilding, not with
`claude update`. The native installs were removed from the Macs the same day.

## `dev.nix`

Imported by `../shared.nix` on every computer. Before 2026-12-11 `darwin.nix`
imported it for the Macs and `../../nixos/mac-apps.nix` for the Legion Go S
and the Vivobook. It was the body of `darwin.nix` until
2026-12-10; the move changed only the order of the Macs' package list. Their
sorted package paths, session variables and `PATH` entries evaluated identical
before and after, and the MacBook's rebuilt system had an empty
`nix store diff-closures` against the running one.

`xcodes` and `duti` are macOS-only and sit behind
`stdenv.hostPlatform.isDarwin`. `enableRust`, `enableVolta` and `enableGolang`
are module arguments with a `false` default. Every machine gets them from the
shared `args` in `lib/default.nix`, fed by `config.local.nix`.

## Work tools in `dev.nix`

`awscli2`, `kubectl`, `k6`, `uv`, `grpcurl`, `cargo-zigbuild`, `nasm`,
`tree-sitter` (the CLI), `go`, `nixfmt` and `opencode` install on every
computer, `duti` on the Macs only. They started as MacBook-only
(`hosts/darwin/macbook-mrscraper`) and were made shared on 2026-12-10. The Mac mini had Homebrew copies of `go`,
`k6`, `kubernetes-cli` and `protobuf`; zap removes those, and these take over.

`zig` is not listed: nixpkgs wraps `cargo-zigbuild` with its own `zig` on
`PATH`.

`google-cloud-sdk` replaces the Homebrew `gcloud-cli` cask. It ships `gcloud`,
`gsutil`, `bq`, `docker-credential-gcloud` and `git-credential-gcloud.sh`, and
the cached build is substituted, not compiled. The store copy is read-only, so
`gcloud components install` fails. Add a component with
`(google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.<name> ])`
instead. None of the Macs had components beyond the defaults when it moved.
The cask linked the git helper as `git-credential-gcloud` (git helper name
`gcloud`); this one is `git-credential-gcloud.sh` (helper name `gcloud.sh`).
No Mac's git config named either when it moved.

Three look covered elsewhere but are not:

- `go` is listed unconditionally, and `enableGolang` (set `false` for every
  machine in `config.local.nix`) now adds only `gopls` and the
  `GOPATH`/`GOBIN` session variables. Go's default `GOPATH` is `~/go` anyway.
- `nixfmt` is in the nixvim formatter config, which uses its own store path,
  so it is not on `PATH`.
- `opencode` used to be expected at `~/.opencode/bin` (its curl installer).
  That directory was dropped from `home.sessionPath` on 2026-12-10, because a
  stale curl install there (v1.18.30 on the Mac mini) shadowed this one.
  `~/.opencode` held only that binary and plugin dependencies for opencode 1.x;
  current versions keep config and plugins in `~/.config/opencode`.

## Browsers

Helium (packaged locally in `../../../pkgs/helium-browser`) is the only browser.
On Linux, `../shared.nix` sets both `BROWSER` and every `xdg.mimeApps` http/html handler
to `helium.desktop`. Adding another browser here does not make it the default;
those handlers would have to change too.

## `bear` on darwin

`dev.nix` overrides nixpkgs' `bear` (4.2.3, nixpkgs 2026-10-16) in two ways,
on darwin only. Linux takes the stock package, which builds and is in the
binary cache; the override would only force a local rebuild there. Without
the override it does not build on macOS:

- **`postInstall`**: the upstream recipe runs `mv $out/lib/libexec.so`, which is
  the Linux filename. On macOS the preload library is `libexec.dylib`, so the
  install step fails. The override swaps in
  `stdenv.hostPlatform.extensions.sharedLibrary`.
- **`doCheck = false`**: three integration tests fail inside the macOS Nix
  sandbox: `forwards_the_exact_signal_received`,
  `signal_tears_down_build_process_tree` and
  `semantic_print_compilers_does_not_block_on_stdin`. They depend on signals and
  timing, which the sandbox breaks. The unit tests pass.

Remove the override once nixpkgs' `bear` builds on darwin as-is.
