# Hostinger VPS — services

Per-app modules for the Hostinger box (`72.62.125.38`).

The KYA apps (field-quote, sales-reporting, bond-closeout, bill-pay,
entity-license-renewal, field-checklist, bid-intake) moved off this box on
2026-09-28 to the `kya-prod` DigitalOcean droplet (`159.203.160.64`, Torchstone
Global team). They run there as Docker Compose projects under `/opt/kya/<app>`,
outside this repo.

## Hermes agent

| Module | Service | Port | Public URL |
|---|---|---|---|
| `hermes.nix` | `hermes-agent` (messaging gateway) + `hermes-backend` (dashboard) | 9119 (loopback) | `https://hermes.randika.dev` |

Uses `services.hermes-agent` from the `hermes-agent` flake input
(`github:NousResearch/hermes-agent`), pinned to revision `22063fc` with
`inputs.nixpkgs.follows = "nixpkgs"`. This pin and these settings reproduce
the Hermes setup that was first deployed outside this repo (system generation
534, 2026-10-20). The package path, unit files, rendered `config.yaml` and
(then) nginx vhost were checked to be byte-identical to that generation.

- State lives in `/var/lib/hermes` (`HERMES_HOME` is `/var/lib/hermes/.hermes`).
  Hermes writes `config.yaml` at runtime; activation merges the Nix `settings`
  into it, so the Nix keys win and all other keys are kept.
- Secrets (API keys) are in `/var/lib/hermes/env`, a root-owned `0600` file on
  the box, not in sops. Activation appends it to `.hermes/.env`.
- `extraPackages = [ chromium ]` plus `AGENT_BROWSER_EXECUTABLE_PATH` give the
  browser tool a Chromium binary.
- `backend.mode = "dashboard"` runs the web dashboard on `127.0.0.1:9119`.
  Caddy proxies `hermes.randika.dev` to it. Caddy passes WebSocket upgrades
  and `X-Forwarded-*` headers by default. The transport sets a 1-hour
  read/write timeout, and `flush_interval -1` turns off buffering so streamed
  output is not held back.
- The `hermes` user lingers, so the gateway has a user D-Bus for cron
  dispatch.

Do not remove this module or the flake input without also deciding what happens
to `/var/lib/hermes`: a deploy without it stops both services and deletes the
`hermes` user and the Caddy site.
