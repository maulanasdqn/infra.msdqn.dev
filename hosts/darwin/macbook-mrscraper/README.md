# MacBook Mrscraper

Apple M2 MacBook Air, 8 cores, **16 GB RAM**, 256 GB SSD. A single-owner work
laptop, enrolled in JumpCloud MDM, so `enableAggressiveTweaks` is **true** here
(see `../README.md`), and Homebrew runs with `cleanup = "zap"`.

## Taking over an existing Homebrew

This Mac had a hand-installed Homebrew in `/opt/homebrew` (a git checkout)
before nix-darwin. With `autoMigrate = false`, which `flake.nix` sets for every
Mac, nix-homebrew's activation finds that checkout and stops with `exit 1`.

`nix-homebrew.autoMigrate = lib.mkForce true` lets activation delete the old
Homebrew git repository and replace it with the Nix-pinned one. Installed
kegs and casks are kept. Once the prefix holds nix-homebrew's marker file, the
migration branch never runs again, so the setting is inert after the first
switch. `mkForce` is needed because `flake.nix` already defines the option at
normal priority.

## Nix build parallelism

The same `determinateNix.customSettings` as `../beast/` (see its README). Like
the M5, the M2 has 4 performance cores and 16 GB, so `cores = 4` holds each
job to the P-core count. `max-jobs = "auto"` resolves to 8 here. The substitution
and download settings matter more than the build ones, because this Mac
substitutes almost everything it switches to.

Before this, the host ran Determinate's defaults: `max-jobs = 8`, `cores = 0`
(every core per job), 16 substitution jobs and 25 HTTP connections.

## Host-only packages

These were installed by hand before nix-darwin. `cleanup = "zap"` uninstalls
every Homebrew package the config does not declare, so they are declared here
to survive the first switch. They are host-local so the other Macs do not pick
them up.

From nixpkgs, through home-manager: `awscli2`, `kubectl`, `k6`, `uv`,
`grpcurl`, `cargo-zigbuild`, `nasm`, `duti`, `tree-sitter` (the CLI), `go`, `nixfmt`,
`opencode`. `zig` is not listed: nixpkgs wraps `cargo-zigbuild` with its own
`zig` on `PATH`, and on Homebrew `zig` was only ever a dependency of
`cargo-zigbuild`.

The last three look covered by the shared config but are not, for this host:

- `go` is behind `enableGolang`, which `config.local.nix` sets to `false` for
  every machine. Adding it here gives the MacBook Go without turning on `gopls`
  and the `GOPATH`/`GOBIN` session variables everywhere. Go's default `GOPATH`
  is `~/go` anyway.
- `nixfmt` is in the nixvim formatter config, which uses its own store path,
  so it is not on `PATH`.
- `opencode` is only expected at `~/.opencode/bin` (its curl installer), which
  this Mac never had. It was a Homebrew formula here.

From Homebrew, because their state or update model is tied to Homebrew:

| Package | Why Homebrew |
|---|---|
| `postgresql@17` | Its data directory is `/opt/homebrew/var/postgresql@17`, and it runs with `brew services`. |
| `php@8.3` | Its `php.ini` and pecl extensions are under `/opt/homebrew/etc/php/8.3`. |
| `gstreamer` | Homebrew's formula bundles the base/good/bad/ugly plugin sets. nixpkgs' `gst_all_1.gstreamer` is the core only. |
| `minio-mc` | The `mc` binary, config in `~/.mc`. nixpkgs removed `minio-client` (abandoned upstream, unfixed security issues), so it comes from Homebrew's formula instead. |
| `gcloud-cli` cask | `gcloud components install` writes into the SDK directory, which a read-only `/nix/store` copy refuses. |
| `kitty` cask | GUI app. Its config in `~/.config/kitty` is not managed here. |

The `font-jetbrains-mono-nerd-font` cask is left out on purpose:
`modules/darwin/fonts` already installs `nerd-fonts.jetbrains-mono` from
nixpkgs, so zap removes the duplicate.

## Shared packages skipped here

`swiftlint` (needs the full Xcode app) and the `chromium` cask (disabled
upstream) are excluded on this host in `../../../modules/darwin/homebrew`.
See that README for why.

## Apps installed outside Homebrew

Chrome, VS Code, Edge, Stynx and the JumpCloud apps in `/Applications` were not
installed by Homebrew, so `cleanup = "zap"` never sees them. They stay until
removed by hand.
