# MacBook Mrscraper

Apple M2 MacBook Air, 8 cores, **16 GB RAM**, 256 GB SSD. A work laptop,
enrolled in JumpCloud MDM. Like every Mac, `enableAggressiveTweaks` is **true**
(see `../README.md`), so Homebrew runs with `cleanup = "zap"`.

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

## Packages and Nix tuning are shared

This host used to carry its own package list (`awscli2`, `kubectl`, `go`,
`opencode`, `postgresql@17`, `php@8.3`, `gcloud-cli`, `kitty`, …) and the Nix
build parallelism settings. Both moved into the shared modules on 2026-12-10 so
every Mac gets them:

- nixpkgs tools: `../../../modules/home/packages/README.md`
- Homebrew formulae and casks: `../../../modules/darwin/homebrew/README.md`
- Nix parallelism: `../../../modules/README.md`

## Shared packages skipped here

`swiftlint` (needs the full Xcode app) and the `chromium` cask (disabled
upstream) are excluded on this host in `../../../modules/darwin/homebrew`.
See that README for why.

## Apps installed outside Homebrew

Claude, Stynx and the JumpCloud apps in `/Applications` were not installed by
Homebrew, so `cleanup = "zap"` never sees them. They stay until removed by
hand. Chrome and Edge are gone; VS Code was removed with its data on
2026-12-10 (see `../README.md`).
