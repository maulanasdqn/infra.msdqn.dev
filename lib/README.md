# lib

`default.nix` builds every machine. `flake.nix` imports it with the flake
inputs and the merged `config.nix` / `config.local.nix`, and calls one builder
per device type:

| Builder | Device type | Machines | What it adds around the host directory |
|---|---|---|---|
| `mkDarwin` | Mac | `macmini-mrscraper`, `macbook-mrscraper`, `beast` | Determinate, home-manager, nix-homebrew with the pinned taps, `modules/nix.nix`, `modules/darwin`, `modules/home/darwin.nix`; clan target `ms@localhost` |
| `mkWorkstation` | NixOS desktop or laptop | `vivobook`, `pc` | home-manager with `modules/home/nixos.nix` |
| `mkHandheld` | NixOS handheld | `legion-go-s` | home-manager; the host sets its own user from `home.nix` |
| `mkServer` | NixOS server | `hostinger`, `digitalocean`, `raspi` | home-manager only when `home` is given (`hostinger` has none) |
| `mkWsl` | NixOS-WSL | `wsl` | NixOS-WSL, home-manager with `modules/home/wsl.nix`; a plain `nixosSystem`, not a clan machine |
| `mkPhone` | nix-on-droid phone (proot) | `honor`, `poco-m4-pro`, `redmi-note-10-pro` | nixpkgs and nixvim 25.11 (root `README.md`, "Stable pins") |
| `mkPhoneHome` | rooted phone, home-manager only | `poco-f3` | a standalone `homeManagerConfiguration` on unstable |

The host directory holds only what that device has and nobody else, and it
imports its system profile from `profiles/` itself: `workstation.nix` on the
workstations, `desktop.nix` on the handheld, `server.nix` on the VPSes and
`base.nix` on the Raspberry Pi and WSL.

## Arguments

`args` is the one set of module arguments every machine gets:

- `nixvim`, `claude-code`, `clan-core`, `sops-nix` and `secretsFile`
- from the config: `sshKeys`, `acmeEmail`, `enableLaravel`, `enableRust`,
  `enableVolta` and `enableGolang`

The builders then add what depends on the device type:

- `username` on every machine
- `enableTilingWM` on the workstations and WSL
- `enableAggressiveTweaks` and `nixpkgs-stable` on the Macs
- `hostname`, `ipAddress` and `gateway` on the VPSes
- the 25.11 `nixvim` and `nixpkgs` on the proot phones

`enableLaravel` is `false` on the handheld, the servers and `poco-f3`.
`enableVolta` is also `false` on `poco-f3`.

Until 2026-12-12 each machine had its own hand-written set, seven in all, and
its own copy of the home-manager block. The sets differed only in which
arguments they left out. A module sees only the arguments it names, so giving
a machine more arguments than it uses changes nothing: all 17 configs had the
same drvPath before and after the move.

Clan machines get the arguments through `_module.args`, because clan owns
`specialArgs`. Those arguments cannot be used in `imports`, which recurses
forever. `mkWsl` and the phones pass them as `specialArgs` and
`extraSpecialArgs`.

`withHomeManager` adds home-manager with `useGlobalPkgs`, `useUserPackages`,
the backup extension `backup`, and the same arguments as `extraSpecialArgs`.
Home modules therefore see the same values as system modules; the root
`README.md` explains why that matters ("specialArgs must reach home-manager").

## Import order

`mkNixos` keeps the order the machines had before the move:

1. the host
2. extra modules (`hermes-agent` on `hostinger`)
3. home-manager
4. the home entry module
5. the arguments

List options such as system packages and udev rules merge in import order.
A different order changes the drvPath even when the system is the same.

`mkNixos` also sets `clan.core.settings.state-version.enable = false` on every
NixOS clan machine. The root `README.md` explains why.
