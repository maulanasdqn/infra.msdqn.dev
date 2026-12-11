# NixOS modules

Shared modules for the NixOS hosts (workstations and VPS).

| File | Purpose |
|---|---|
| `performance.nix` | Workstation performance tuning |
| `sops.nix` | Secret management via sops-nix |
| `mac-apps.nix` | The Macs' app set from nixpkgs, for Linux hosts |

## mac-apps.nix

Gives a NixOS host the apps every Mac has: `../home/packages/dev.nix` for the
user, `glab` and `clan-cli`, the Pritunl client with its root daemon, and the
nixpkgs equivalent of each Homebrew formula and cask in
`../darwin/homebrew`. Imported by `hosts/workstation/legion-go-s/apps.nix` and
`hosts/workstation/vivobook`. The mapping from Homebrew names, and what has
no Linux equivalent, is in `hosts/workstation/legion-go-s/README.md`.

It leaves fonts, nix-ld, Docker and the Android SDK to the host:
`profiles/workstation.nix` already brings all four on the workstations, with
settings that differ from the Legion Go S. Pritunl's service and Slack and
Discord are also declared by the workstation profile and
`../home/packages/nixos.nix`; on the Vivobook both definitions apply, which
is harmless (same packages, same `wantedBy`).

`dev.nix` adds `rustup` when `enableRust` is true. The workstations already
get nixpkgs' `rustc` and `cargo` from `../home/packages/cli.nix`, and
`rustup` ships its own `cargo`/`rustc` proxies, so the two would collide in
the home-manager profile. `mkWorkstationSpecialArgs` in `flake.nix` therefore
passes `enableRust = false`; nothing else on the workstations reads it.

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
