# Darwin hosts

One directory per Mac. Each is instantiated through `mkDarwinMachine` in
`flake.nix`, which supplies the shared stack (`modules/nix.nix`,
`modules/darwin`, `modules/home/darwin.nix`) plus the host module here.

| Host | Machine | `enableAggressiveTweaks` |
|---|---|---|
| `beast/` | Apple M5, 10 cores (4P + 6E), 16 GB | true |
| `macbook-mrscraper/` | Apple M2 MacBook Air, 8 cores (4P + 4E), 16 GB | true |
| `macmini-mrscraper/` | Apple M4 Mac mini, 10 cores (4P + 6E), 16 GB | true |

All three Macs run the same settings, packages and Nix tuning. The flag gates
machine-wide behaviour — firmware NVRAM boot-args, HID remap, global power
management, system-wide PostgreSQL and Homebrew `cleanup = "zap"`. See
`../../modules/darwin/README.md`.

Keep shared policy in `modules/`. A host module holds only what is true of that
one machine and cannot be shared:

| Host | Host-only setting | Why |
|---|---|---|
| all | `networking` names | Identity. |
| `macbook-mrscraper/` | `nix-homebrew.autoMigrate = mkForce true` | One-time takeover of a hand-installed Homebrew; inert since. |
| `macbook-mrscraper/` | no `swiftlint`, no `chromium` (gated in `modules/darwin/homebrew`) | Cannot install there: no full Xcode, and the cask is disabled upstream. |
| `macmini-mrscraper/` | `microsoft-edge` cask | Used on the mini only. |
| `macmini-mrscraper/` | `http2 = false` | Works around a fetcher hang seen on that machine. |
| `macmini-mrscraper/` | never sleeps, display never sleeps | It is the always-on box reached over Tailscale; the laptops must sleep. |
