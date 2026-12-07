# beast — Apple M5

10 cores (4 performance + 6 efficiency), **16 GB RAM**, macOS 26.

## Nix build parallelism

RAM is the binding constraint here, not cores. Determinate's defaults resolve to
`max-jobs = 10` (one per core) with `cores = 0` (unlimited threads per job),
which permits **up to 100 concurrent compile threads on 10 cores**. On 16 GB
that swaps rather than computes — this machine already sits at ~3 GB of its
4 GB swap in ordinary use, so the default is actively slower than a lower
setting, not merely risky.

| Setting | Value | Reasoning |
|---|---|---|
| `max-jobs` | `auto` (10) | Concurrent derivations, one per core. Peak memory is roughly per-job, so this is the setting to lower if the Mac swaps. |
| `cores` | 4 | Threads per job, the P-core count. Worst case is 40 threads, not the default's 100. |
| `max-substitution-jobs` | 64 | This Mac substitutes far more than it builds. Downloads are I/O bound and cheap in memory. |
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
low.

## Not enabled: the Linux builder

`determinateNix.nixosVmBasedLinuxBuilder` would let this Mac build
`x86_64-linux` closures locally instead of on the VPS. It is deliberately off —
the VM wants several GB of RAM this machine does not have. The Hostinger VPS
builds its own system instead (see `../../vps/hostinger/README.md`).
