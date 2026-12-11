# Hosts

One directory per machine.

| Path | Kind |
|---|---|
| `vps/hostinger/` | Production VPS — Hermes behind Caddy, GitHub Actions runners |
| `vps/digitalocean/` | DigitalOcean VPS |
| `workstation/vivobook/` | NixOS laptop (Asus) |
| `workstation/pc/` | NixOS desktop — hardware config still a placeholder |
| `workstation/legion-go-s/` | Lenovo Legion Go S — NixOS + its own copy of the Jovian parts it uses; standalone home-manager while it still runs SteamOS |
| `android/phone/` | nix-on-droid module shared by `honor`, `poco-m4-pro` and `redmi-note-10-pro` |
| `android/honor/` | nix-on-droid on HONOR X9c |

Darwin hosts are instantiated in `flake.nix` from the host modules in
`darwin/`; all three Macs share one config. See `darwin/README.md`.

Each host imports a profile from `../profiles/` rather than restating policy.
