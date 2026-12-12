# nix-anywhere

My personal unified Nix configuration for both **NixOS** and **macOS** (nix-darwin), with home-manager and nixvim.

## Structure

```
.
├── flake.nix                       # Main entry point: one line per machine
├── lib/                            # One builder per device type (mkDarwin, mkWorkstation, mkServer, ...)
├── flake.lock
├── config.nix                      # User configuration (gitignored, local only)
├── config.example.nix              # Example configuration (copy to config.nix)
├── .envrc                          # Direnv integration
├── hosts/
│   ├── workstation/                # NixOS workstation configs
│   │   ├── vivobook/               # Asus Vivobook laptop
│   │   ├── legion-go-s/            # Lenovo Legion Go S (NixOS with Steam Game Mode / SteamOS home-manager)
│   │   │   └── pkgs/               # Game Mode packages: neptune kernel, gamescope, Steam, steamos-manager
│   │   └── pc/                     # Desktop PC
│   └── vps/                        # VPS configurations (nixos-anywhere)
│       ├── hostinger/              # Hostinger VPS (static IP, BIOS)
│       │   ├── default.nix
│       │   ├── hardware.nix
│       │   ├── disk-config.nix
│       │   └── services/           # Self-hosted services
│       │       ├── n8n.nix
│       │       ├── uptime-kuma.nix
│       │       ├── netdata.nix
│       │       ├── glitchtip.nix
│       │       ├── mailserver.nix
│       │       ├── roundcube.nix
│       │       └── minio.nix
│       └── digitalocean/           # DigitalOcean Droplet (DHCP, hybrid boot)
├── profiles/
│   ├── base.nix                    # Base profile for all systems
│   ├── desktop.nix                 # Every NixOS computer with a screen (vivobook, pc, legion-go-s)
│   ├── workstation.nix             # desktop.nix + PC extras (vivobook, pc)
│   ├── server.nix                  # Server profile (hardened SSH, fail2ban, podman)
│   ├── nginx.nix                   # nginx + its fail2ban jails (DigitalOcean only)
│   └── caddy.nix                   # Caddy + its fail2ban jails (Hostinger only)
├── templates/                      # Devenv project templates
│   ├── laravel/
│   ├── nodejs/
│   └── rust/
└── modules/
    ├── nix.nix                     # Nix/Determinate settings
    ├── darwin/                     # macOS-specific modules
    │   ├── default.nix
    │   ├── defaults/               # macOS system defaults
    │   ├── fonts/
    │   ├── homebrew/
    │   ├── packages/
    │   ├── security/
    │   └── system/
    ├── nixos/                      # NixOS-specific modules
    │   ├── mac-apps.nix            # the Macs' apps from nixpkgs (via profiles/desktop.nix)
    │   ├── android.nix             # full Android SDK with the emulator (workstations)
    │   ├── performance.nix         # zram, sysctl, VA-API (workstations)
    │   ├── adguard/                # AdGuard Home (raspi)
    │   ├── sops.nix                # sops-nix secrets (hostinger)
    │   └── git-sync.nix            # VPS config sync from git
    └── home/
        ├── darwin.nix              # macOS home entry point
        ├── nixos.nix               # NixOS workstation home entry point
        ├── shared.nix              # the home config every computer imports
        ├── packages/
        │   ├── cli.nix             # CLI tools: every computer and phone
        │   └── dev.nix             # dev and embedded tools: every computer and phone
        ├── hyprland/               # NixOS-only (Wayland compositor)
        ├── docker/                 # aliases everywhere, Colima on macOS
        ├── laravel/                # PHP 8.3, Composer, database clients
        ├── services/               # macOS-only
        ├── sops/                   # macOS-only
        ├── wallpaper/              # macOS-only
        └── ... (shared)
            ├── git/
            ├── neovim/
            ├── starship/
            ├── ssh/
            ├── tmux/
            └── zsh/
```

## What's Included

### Shared (every computer)

The three Macs, the Legion Go S, the Vivobook, the PC and the Android phones
import one home config, `modules/home/shared.nix`, so the shell, editor,
tools and dotfiles are the same on all of them. GUI apps match too: Homebrew casks on the Macs,
their nixpkgs equivalents on Linux (`modules/nixos/mac-apps.nix`). What
differs is only what one platform or device cannot share; see
`modules/home/README.md`.

| Component | Description |
|-----------|-------------|
| **Neovim** | Full IDE with LSP, Treesitter, Telescope, Rose Pine theme, claudecode.nvim |
| **Zsh** | Oh-My-Zsh, syntax highlighting, autosuggestions |
| **Starship** | Cross-shell prompt |
| **Tmux** | Terminal multiplexer with Rose Pine theme |
| **Git** | Git configuration with delta and LFS |
| **SSH** | Aliases for every tailnet machine |
| **Herdr** | Agent multiplexer: the CLI and its config |
| **CLI and dev tools** | `modules/home/packages/cli.nix` and `dev.nix`, including the embedded (ESP32, probe-rs) tools |

### macOS (nix-darwin)

| Component | Description |
|-----------|-------------|
| **Herdr** | Agent multiplexer: CLI from nixpkgs, desktop app from Homebrew (`herdr-app`) |
| **Homebrew** | Casks and formulae |
| **Colima** | Docker runtime |
| **Laravel** | PHP development environment (optional) |
| **Sops-nix** | Secrets management |

### NixOS

| Component | Description |
|-----------|-------------|
| **KDE Plasma** | Desktop environment on `vivobook` (Plasma 6, SDDM on Wayland) |
| **Hyprland** | Wayland compositor on `pc` (`enableTilingWM`) |
| **Herdr** | Agent multiplexer: CLI from nixpkgs, desktop app from `pkgs/herdr-app` |
| **Waybar** | Status bar (optional) |
| **Wofi** | Application launcher (optional) |
| **PipeWire** | Audio |

### Handheld (Lenovo Legion Go S)

NixOS with SteamOS's Game Mode, written as plain config in the host directory
(adapted from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS)),
that replaces SteamOS on the Legion Go S. Installed, in daily use and tested on
the hardware: it works the same as SteamOS.

| Component | Description |
|-----------|-------------|
| **Game Mode** | Boots straight into Steam (gamescope), with Valve's `neptune` kernel |
| **Desktop Mode** | KDE Plasma, with "Switch to Desktop" and "Return to Gaming Mode" |
| **SteamOS parity** | steamos-manager (TDP, performance), InputPlumber, zram, sysctl and kernel cmdline from SteamOS |
| **Maximum power** | PPT limits raised to the firmware ceiling at boot and after resume |
| **Decky Loader** | Plugins in Game Mode |
| **Emulation** | EmuDeck, Steam ROM Manager and AppImages on the SD card |

Details, the SteamOS parity table and the install steps:
[`hosts/workstation/legion-go-s/README.md`](hosts/workstation/legion-go-s/README.md).

## Installation

### macOS

```bash
# Prerequisites: Determinate Nix
# https://determinate.systems/posts/determinate-nix-installer

# Clone the repo
git clone git@github.com:maulanasdqn/nix-anywhere.git ~/.config/nix
cd ~/.config/nix

# Create your configuration
cp config.example.nix config.nix
nvim config.nix

# Build and apply
nix develop --command rebuild
```

### Workstation (NixOS)

```bash
# Clone the repo
git clone git@github.com:maulanasdqn/nix-anywhere.git ~/.config/nix
cd ~/.config/nix

# Create your configuration
cp config.example.nix config.nix
nvim config.nix

# Generate hardware config (first time only)
sudo nixos-generate-config --show-hardware-config > hosts/workstation/vivobook/hardware.nix

# Build and apply (pick the machine: vivobook or pc)
sudo nixos-rebuild switch --flake .#vivobook
sudo nixos-rebuild switch --flake .#pc
```

### Handheld (Legion Go S)

First install: boot the NixOS installer and run `hosts/workstation/legion-go-s/install.sh`
(it wipes the NVMe; see the host README). After that:

```bash
# On the device
sudo nixos-rebuild switch --flake ~/infra.msdqn.dev#legion-go-s

# Or from another machine
clan machines update legion-go-s
```

### VPS Deployment (nixos-anywhere)

Deploy NixOS to a fresh VPS running Ubuntu/Debian:

```bash
# Hostinger VPS (uses static IP, BIOS boot, LTS kernel)
nix run github:nix-community/nixos-anywhere -- \
  --flake .#hostinger --build-on remote root@<VPS_IP>

# DigitalOcean Droplet (uses DHCP, hybrid BIOS/EFI boot)
nix run github:nix-community/nixos-anywhere -- \
  --flake .#digitalocean --build-on remote root@<VPS_IP>
```

#### Using Cachix for Faster Deployments

Pre-built binaries are available on Cachix. For faster fresh VPS deployments:

```bash
# Deploy with Cachix substituter (skips building Rust/Node apps from scratch)
nix run github:nix-community/nixos-anywhere -- \
  --flake .#hostinger --build-on remote \
  --env 'NIX_CONFIG=extra-substituters = https://msdqn.cachix.org; extra-trusted-public-keys = msdqn.cachix.org-1:ZXbpVr3DqsceNIVLZEfXdXlnPOPxak/PKztmFXBqnfI=' \
  root@<VPS_IP>
```

#### Build Here, Deploy There

Since local Mac (aarch64-darwin) can't cross-compile to VPS (x86_64-linux), use an existing VPS as remote builder:

```bash
# Build on VPS and deploy to another VPS
ssh root@<BUILD_VPS_IP> "nixos-rebuild switch --flake /etc/nixos#<TARGET_CONFIG> --target-host root@<TARGET_VPS_IP>"
```

**VPS Provider Configurations:**

| Provider | Boot Mode | Disk Device | Network | Kernel |
|----------|-----------|-------------|---------|--------|
| Hostinger | BIOS (GRUB) | `/dev/sda` | Static IP | LTS 6.6 |
| DigitalOcean | Hybrid BIOS/EFI | `/dev/vda` | DHCP | Latest |

**Note:** Configure your VPS settings in `config.nix` before deployment. The file is gitignored - copy from `config.example.nix`.

### Pre-built Packages on Cachix

The following heavy packages are pre-built and available on `msdqn.cachix.org`:

| Package | Description | Size |
|---------|-------------|------|
| **ydm-api** | YDM API Gateway (Rust) | ~45 MiB |
| **ydm-auth-server** | YDM Auth gRPC Service (Rust) | ~50 MiB |
| **ydm-companions-server** | YDM Companions gRPC (Rust) | ~13 MiB |
| **ydm-conversations-server** | YDM Conversations gRPC (Rust) | ~15 MiB |
| **ydm-subscriptions-server** | YDM Subscriptions gRPC (Rust) | ~14 MiB |
| **ydm-storage-server** | YDM Storage gRPC (Rust) | ~18 MiB |
| **ydm-voice-server** | YDM Voice gRPC (Rust) | ~7 MiB |
| **ydm-frontend** | YDM Frontend (Next.js) | ~164 MiB |
| **echo-backend** | Echo Backend API (Rust) | ~64 MiB |
| **bundle-social-service** | Bundle Social (NestJS) | ~100 MiB |
| **bsmart-landing** | BSmart Landing (Next.js) | ~37 MiB |

### VPS Services (Hostinger)

The Hostinger VPS includes the following self-hosted services:

| Service | Description | URL Pattern |
|---------|-------------|-------------|
| **Personal Website** | Astro SSR application | `yourdomain.com` |
| **n8n** | Workflow automation | `n8n.yourdomain.com` |
| **Uptime Kuma** | Uptime monitoring | `uptime.yourdomain.com` |
| **Netdata** | System monitoring | `netdata.yourdomain.com` |
| **Glitchtip** | Error tracking (Sentry alternative) | `glitchtip.yourdomain.com` |
| **Mail Server** | Full email server (docker-mailserver) | `mail.yourdomain.com` |
| **Roundcube** | Webmail client | `webmail.yourdomain.com` |
| **Minio** | S3-compatible object storage | `minio.yourdomain.com` / `s3.yourdomain.com` |

#### Required Environment Files

Each service requires environment files with secrets. Create these on the VPS before deployment:

```bash
# Glitchtip
/etc/glitchtip.env          # DATABASE_URL, SECRET_KEY, REDIS_URL, etc.
/etc/glitchtip-postgres.env # POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB

# Mail Server
/etc/mailserver.env         # SSL_TYPE, SSL_CERT_PATH, SSL_KEY_PATH, etc.

# Roundcube
/etc/roundcube.env          # ROUNDCUBEMAIL_DB_*, etc.
/etc/roundcube-db.env       # POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB

# Minio
/etc/minio.env              # MINIO_ROOT_USER, MINIO_ROOT_PASSWORD, etc.

# Personal Website
/etc/personal-website.env   # SENTRY_DSN, etc.
```

#### Required DNS Records

For the mail server to work properly, add these DNS records:

| Type | Name | Value |
|------|------|-------|
| A | `mail` | `<VPS_IP>` (DNS only, no proxy) |
| A | `minio` | `<VPS_IP>` |
| A | `s3` | `<VPS_IP>` |
| MX | `@` | `mail.yourdomain.com` (priority 10) |
| TXT | `@` | `v=spf1 mx a:mail.yourdomain.com ~all` |
| TXT | `mail._domainkey` | `<DKIM_KEY>` |
| TXT | `_dmarc` | `v=DMARC1; p=quarantine; rua=mailto:postmaster@yourdomain.com` |

**Important:** Set the PTR (reverse DNS) record for your VPS IP to `mail.yourdomain.com` in your VPS provider's control panel.

#### Managing Email Accounts

```bash
# Add email account
ssh root@<VPS_IP> "podman exec -it mailserver setup email add user@yourdomain.com"

# List email accounts
ssh root@<VPS_IP> "podman exec mailserver setup email list"

# Generate DKIM key
ssh root@<VPS_IP> "podman exec mailserver setup config dkim"
```

### VPS Git Sync

After initial deployment, VPS servers automatically sync configuration from git:

```bash
# Config is cloned to /etc/nixos-config on first rebuild
# Auto-sync runs hourly via systemd timer

# Manual sync
ssh root@<VPS_IP> "systemctl start nixos-config-sync.service"

# Check sync status
ssh root@<VPS_IP> "systemctl status nixos-config-sync.timer"
```

**Workflow:**
1. Edit config locally and push to GitHub
2. VPS auto-pulls and rebuilds hourly (or trigger manually)

## Configuration

Edit `config.nix` to customize your setup:

```nix
{
  # Darwin (macOS)
  darwinUsername = "your-username";
  darwinHostname = "your-mac-hostname";

  # Workstation (NixOS) — Asus Vivobook laptop
  workstationVivobookUsername = "your-username";
  workstationVivobookHostname = "vivobook";
  workstationVivobookEnableTilingWM = false;  # true adds hyprland, waybar, wofi

  # Workstation (NixOS) — desktop PC
  workstationPcUsername = "your-username";
  workstationPcHostname = "pc";
  workstationPcEnableTilingWM = true;  # hyprland, waybar, wofi

  # VPS - Hostinger
  vpsHostingerUsername = "your-username";
  vpsHostingerHostname = "your-vps-hostname";
  vpsHostingerIP = "your-vps-ip";
  vpsHostingerGateway = "your-gateway-ip";

  # ACME (Let's Encrypt)
  acmeEmail = "your-email@example.com";

  # VPS - DigitalOcean
  vpsDigitalOceanUsername = "your-username";
  vpsDigitalOceanHostname = "your-droplet-hostname";

  # Development tools
  enableLaravel = true;  # PHP, Composer, MySQL, PostgreSQL, Redis
  enableRust = true;     # Rust toolchain (rustup)
  enableVolta = true;    # Node.js version manager

  # SSH public keys
  sshKeys = [
    "ssh-ed25519 AAAAC3Nza... user@example.com"
  ];
}
```

### Configuration Options

| Option | Platform | Description |
|--------|----------|-------------|
| `darwinUsername` | macOS | Your macOS username |
| `darwinHostname` | macOS | Machine hostname |
| `workstationVivobookUsername` | Workstation | Vivobook laptop username |
| `workstationVivobookHostname` | Workstation | Vivobook hostname |
| `workstationVivobookEnableTilingWM` | Workstation | Add hyprland/waybar/wofi (off: the laptop runs KDE Plasma) |
| `workstationPcUsername` | Workstation | Desktop PC username |
| `workstationPcHostname` | Workstation | Desktop PC hostname |
| `workstationPcEnableTilingWM` | Workstation | Enable hyprland/waybar/wofi |
| `vpsHostingerUsername` | VPS | Hostinger VPS username |
| `vpsHostingerHostname` | VPS | Hostinger VPS hostname |
| `vpsHostingerIP` | VPS | Hostinger static IP address |
| `vpsHostingerGateway` | VPS | Hostinger gateway IP |
| `vpsDigitalOceanUsername` | VPS | DigitalOcean username |
| `vpsDigitalOceanHostname` | VPS | DigitalOcean hostname |
| `acmeEmail` | VPS | Email for Let's Encrypt SSL certificates |
| `enableLaravel` | macOS | Enable PHP/Laravel stack |
| `enableRust` | Computers | Rust from `rustup` instead of nixpkgs' toolchain |
| `enableVolta` | macOS | Enable Volta (Node.js manager) |
| `sshKeys` | All | SSH public keys for authorized access |

## Usage

### macOS

```bash
# Rebuild
sudo darwin-rebuild switch --flake .#mrscraper

# Or use the helper
nix develop --command rebuild
```

### Workstation

```bash
# Rebuild (pick the machine: vivobook or pc)
sudo nixos-rebuild switch --flake .#vivobook
sudo nixos-rebuild switch --flake .#pc

# Or use the helper in dev shell
nix develop --command rebuild
```

### VPS (Hostinger)

Recipes live in the root `justfile`; `just` and `clan` come from the dev shell.

```bash
just          # list recipes
just deploy   # clan machines update hostinger, built on the VPS itself
just provision <machine> <ip>   # wipe a fresh VPS and install NixOS on it
just deploy-raspi              # clan machines update raspi, built on the Pi itself
```

`provision` runs `clan machines install` against `root@<ip>` with
`--build-on remote`: it kexecs the box into a NixOS installer, partitions it
with disko, installs and reboots. It **erases the target disk**; clan asks for
confirmation before starting. `<machine>` is a clan machine from `flake.nix`
(`hostinger`, `digitalocean`). The Hostinger config uses a static IP from
`config.nix`, so set `vpsHostingerIP` to the new box before provisioning it.

`deploy` uses the VPS as both build and target host because a Mac cannot
cross-compile to `x86_64-linux`. Each switch restarts all containers, so expect
roughly two minutes of 502s on the apps.

## Keybindings

### Workstation (Hyprland)

| Key | Action |
|-----|--------|
| `Super + Enter` | Open terminal |
| `Super + 1-9` | Switch workspace |
| `Super + Shift + 1-9` | Move window to workspace |
| `Super + h/j/k/l` | Focus window |
| `Super + Shift + h/j/k/l` | Move window |
| `Super + d` | Open Wofi |
| `Super + q` | Close window |

### Neovim

| Key | Action |
|-----|--------|
| `<Space>` | Leader key |
| `<leader>e` | Toggle file tree |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `gd` | Go to definition |
| `gr` | Find references |
| `K` | Hover docs |
| `<leader>ca` | Code action |

### Tmux

| Key | Action |
|-----|--------|
| `Ctrl+a` | Prefix key |
| `prefix + \|` | Vertical split |
| `prefix + -` | Horizontal split |
| `prefix + h/j/k/l` | Navigate panes |

## Shell Aliases

| Alias | Command |
|-------|---------|
| `v` | nvim |
| `t` | tmux startup script |
| `gs` | git status |
| `ga` | git add |
| `gc` | git commit |
| `gp` | git push |
| `ls` | eza --icons |
| `ll` | eza -la --icons |
| `cat` | bat |

## License

MIT

## Design notes (flake.nix)

Decisions in `flake.nix` and `lib/` that are not obvious from the code.
`lib/README.md` describes the builders: one per device type, one shared set
of module arguments, and home-manager wired the same way on every machine.

### `enableAggressiveTweaks`

Gates machine-wide, single-owner behaviour: firmware NVRAM boot-args, HID
keyboard remap, global power management, performance LaunchDaemons, system-wide
PostgreSQL, and Homebrew `cleanup = "zap"`.

```
true  -> every Mac (each has a single account)
false -> a Mac shared with a second account (safe defaults)
```

### specialArgs must reach home-manager

The same arguments are passed into home-manager (`withHomeManager` in `lib/`),
so `nixvim` and the other shared inputs are available to HM submodules **at
import-resolution time**. Without this, `neovim/hm.nix` references `nixvim` in
its `imports` list but can only see it via `_module.args`, which triggers an
infinite recursion.

### Stable pins for the proot phones (nix-on-droid)

The proot phones (`honor`, `poco-m4-pro`, `redmi-note-10-pro`, built by
`mkPhone`) use the **25.11 release** of nixpkgs, home-manager and nixvim, not
unstable:

- 25.11 predates the glibc 2.42 / nix 2.31.3 change that broke nix-on-droid
  proot builds (nix-on-droid #495).
- Its aarch64 binaries — vim plugins, treesitter grammars, LSPs — are fully
  cached by Hydra, so the phone substitutes instead of compiling on-device.
- nixvim `main` pins neovim 0.12 (glibc 2.42), which **freezes at TUI startup**
  under proot (#495/#539).
- home-manager `master` requires nixpkgs-unstable internals (lib/services) that
  25.11 lacks.

### Hosts

Darwin: Mac mini, MacBook and "beast", all on the same full single-owner
config. NixOS: `vivobook` laptop, `pc` desktop.
VPS: Hostinger and DigitalOcean — `disko` and `sops-nix` come from clan-core
(DigitalOcean takes only `disko`).

### `system.stateVersion` comes from the config, not clan vars

clan-core turns on its `state-version` generator by default. On a machine's
first `clan machines update` it writes the stateVersion to
`vars/per-machine/<machine>/state-version/version/value`, then sets
`system.stateVersion` from that file with `mkDefault`. Every machine here
already sets the value in its config, and that always beats `mkDefault`:

- `25.05` in `profiles/base.nix`
- `26.11` on the Legion
- `27.05` on the vivobook

So the files decided nothing, and some went stale. A `workstation` entry
outlived the machine, which was split into `vivobook` and `pc`. The vivobook's
file still said `25.05` after its reinstall on 27.05.

`mkNixos` in `lib/default.nix` sets
`clan.core.settings.state-version.enable = false` on every NixOS clan machine. `vars/` was deleted on
2026-12-12, and all ten systems had the same drvPath before and after. The
setting is in the builder and not in `profiles/base.nix`, because `wsl` also
imports `base.nix` but is not a clan machine, so the option does not exist
there. The Macs never had a generator. A clan generator added later will create
`vars/` again, and that is expected.

### Excluded modules

`rkm-backend` is excluded from the VPS build so no cargo compile runs on the
box; `roasting-startup` likewise. `dinix` is disabled until that repo gains a
`flake.nix`.

### Local Mac deploys

Require SSH enabled on the Mac: System Settings → Sharing → Remote Login.
