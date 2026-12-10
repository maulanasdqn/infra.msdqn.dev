# Modules

Reusable configuration, grouped by platform.

| Directory | Scope |
|---|---|
| `darwin/` | macOS (nix-darwin) |
| `nixos/` | NixOS hosts |
| `home/` | home-manager, shared across platforms |

Several `home/` modules use a two-file wrapper pattern so the same config works
under full NixOS/Darwin **and** standalone single-user home-manager on
nix-on-droid. See `home/README.md`.

## nix.nix — Determinate Nix (darwin only)

Imported only from `mkDarwinMachine` in `flake.nix`, so everything in it is
macOS-specific. It is *not* applied everywhere.

`nix.enable = false` hands Nix management to **Determinate Nix**. The important
consequence is that **nix-darwin's `nix.gc.*` and `nix.optimise.*` options do
nothing** — they are guarded by `nix.enable`. Store maintenance must therefore
be expressed as raw settings in `determinateNix.customSettings`, or as a launchd
job. Do not "fix" missing GC by adding `nix.gc.automatic`; it will silently have
no effect.

### Store maintenance

Determinate's defaults leave a Mac with no maintenance at all —
`auto-optimise-store = false`, `min-free = 0`, `max-free` effectively infinite.
Left alone the store grows without bound and never deduplicates. This one
reached **82 GB with 54,000 dead paths and 27 system generations**, the oldest
ten still pinning nixpkgs `26.05` and four more pinning `26.11.d5bd9cd`.

| Setting | Value | Effect |
|---|---|---|
| `auto-optimise-store` | `true` | Hardlinks identical files after every build |
| `min-free` | 10 GiB | Below this free space, Nix garbage-collects mid-build |
| `max-free` | 50 GiB | Collection stops once this much is free |

`launchd.daemons.nix-gc` runs `nix-collect-garbage --delete-older-than 30d`
weekly (Sunday 04:00) at low IO priority and `Nice = 10`, so it never competes
with foreground work. Logs to `/var/log/nix-gc.log`.

Thirty days is deliberate: a month of rollback points, without generations
accumulating forever.

### Binary caches and trust

`extra-substituters` carries three caches beyond `cache.nixos.org`:

| Cache | Why |
|---|---|
| `msdqn.cachix.org` | Your own. `profiles/server.nix` has always used it; the Macs did not, so they rebuilt from source what the cache already had. |
| `devenv.cachix.org` | Every `templates/*/flake.nix` declares it. |
| `nix-on-droid.cachix.org` | aarch64 substitutes for the phone host. |

Public keys are copied from the authoritative places in this repo —
`profiles/server.nix` for msdqn, the templates for devenv. Do not retype a
cache key from memory; a wrong key does not error loudly, it just silently
fails signature checks and the machine builds from source instead.

**`trusted-users` must include the primary user.** With only `root` trusted, a
flake's own `extra-substituters` are silently ignored — so the devenv caches
declared in `templates/` never applied, and every clan invocation needed
`--option accept-flake-config true` to work around it. `nix store ping --json`
reports `trusted: false` when this is wrong.

Two things to know:

- The daemon reads `trusted-users` **at startup**. After changing it, restart
  with `sudo launchctl kickstart -k system/systems.determinate.nix-daemon`, or
  the setting appears in `nix config show` while still not taking effect.
- A trusted user can add substituters and insert store paths. Every Mac here
  has a single account that already has sudo, so that is no escalation. On a
  Mac shared with another account, only the primary user becomes trusted.

`connect-timeout = 5` (down from 15) so an unreachable substituter fails over
quickly instead of stalling every fetch.

### Performance settings

`eval-cores = 0` plus the `parallel-eval` and `build-time-fetch-tree`
experimental features enable Determinate's parallel evaluator.
`download-buffer-size` is raised to 128 MiB because the default is small enough
to bottleneck substitution on a fast connection.

### Build parallelism

The same on every Mac. All three have 16 GB and 4 performance cores (M2: 4P +
4E, M4 and M5: 4P + 6E), so one set of numbers fits. Until 2026-12-10 these
lived in `hosts/darwin/beast` and `hosts/darwin/macbook-mrscraper`, and the
Mac mini ran Determinate's defaults.

RAM is the binding constraint, not cores. Determinate's defaults resolve to
`max-jobs` = one per core with `cores = 0` (unlimited threads per job), which
on a 10-core Mac permits **up to 100 concurrent compile threads**. On 16 GB
that swaps rather than computes — beast already sat at ~3 GB of its 4 GB swap
in ordinary use, so the default is actively slower than a lower setting, not
merely risky.

| Setting | Value | Reasoning |
|---|---|---|
| `max-jobs` | `auto` (8 or 10) | Concurrent derivations, one per core. Peak memory is roughly per-job, so this is the setting to lower if a Mac swaps. |
| `cores` | 4 | Threads per job, the P-core count. Worst case is 40 threads, not the default's 100. |
| `max-substitution-jobs` | 64 | These Macs substitute far more than they build. Downloads are I/O bound and cheap in memory. |
| `http-connections` | 128 | Same reasoning — parallel fetch is the real bottleneck for a config machine. |
| `keep-going` | true | Build everything buildable before reporting failure. |
| `warn-dirty` | false | Silences the dirty-tree warning on every local eval. |
| `download-attempts` | 3 | Retry a failed substitute download before giving up, so one flaky fetch doesn't fail the whole switch. |

The first version of this table was `max-jobs = 4`, `cores = 2`, 32
substitution jobs and 50 HTTP connections. All four were raised later.

`profiles/server.nix` makes the same trade in the other direction for the VPS
(`max-jobs = 1`, `cores = 2`) because that box has less RAM still.

If you raise these, watch `sysctl vm.swapusage` during a large build. Swap
growth means `max-jobs` is too high; idle P-cores with free RAM mean it is too
low. A Mac with different RAM should override these in its host module rather
than change them here.

### direnv holds the store open

`.direnv` directories are GC roots — this repo alone had **88** of them pinning
old flake inputs, and they survive garbage collection by design. If a project is
finished, delete its `.direnv` before expecting its inputs to be collected.
