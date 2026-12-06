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

## GitHub Actions runners

| Runner | Service | Repository | Visibility |
|---|---|---|---|
| `bonfold` | `github-runner-bonfold` | `maulanasdqn/bonfold.com` | private |
| `skyla-kernel` | `github-runner-skyla-kernel` | `maulanasdqn/skyla-kernel` | public |

GitHub has no runners for a user account, only for an organization or a
repository. So each repository has its own runner. Each runner registers as
`hostinger` with the labels `self-hosted`, `Linux` and `X64`, and with
`replace = true`.

The BonFold CI runs its Linux jobs (`core`, `android`, `web`) here. Its macOS
jobs (`trainer`, `ios`) cannot run on this box. The skyla-kernel CI runs all of
its jobs here. That runner also has `shaderc`, because the `skyla-shaders` build
script calls `glslc`.

- Each runner has its own system user, `github-runner-<name>`. A job of one
  repository cannot read the work folder of the other.
- WARNING: skyla-kernel is public. A pull request from a fork can run any code
  on this box. The repository setting "Require approval for all external
  contributors" stops this. Do not turn it off.
- The token of a runner is in `/var/lib/github-runner-<name>.token`, a
  root-owned `0600` file on the box, not in sops. A registration token expires
  after 1 hour. The runner needs it only for the first registration and keeps
  its credentials in `/var/lib/github-runner/<name>`. To register a runner
  again, write a new token:

  ```sh
  gh api -X POST repos/<repository>/actions/runners/registration-token -q .token \
    | ssh root@72.62.125.38 'install -m 600 /dev/stdin /var/lib/github-runner-<name>.token'
  ssh root@72.62.125.38 'rm -rf /var/lib/github-runner/<name> && systemctl restart github-runner-<name>'
  ```

- The work folder is `/var/lib/github-runner-work/<name>` on disk, not the
  default in `/run`. `/run` is RAM, and the Cargo and Gradle caches are large.
  The module sets `HOME` to the work folder and empties it at each service
  start, so the caches last until the next restart.
- The home of each runner user is also its work folder. Java does not read
  `HOME`. It reads the home from the user database, and the default home of a
  system user is the read-only `/var/empty`. Without this, `sdkmanager` cannot
  write `~/.android/cache` and Gradle cannot write `~/.gradle`.
- Jobs download Rust, Java, Node and the Android SDK as prebuilt Linux
  binaries. `programs.nix-ld` gives them a dynamic loader and common libraries.
  systemd services do not get the session variables, so `NIX_LD` and
  `NIX_LD_LIBRARY_PATH` are set in `extraEnvironment`.
- `gcc` is on the path because Cargo needs a C linker and `cc` build scripts.
- The module puts only `bash`, `coreutils`, `git`, `gnutar` and `gzip` on the
  path. The actions need more: `dtolnay/rust-toolchain` calls `curl` to install
  rustup, and the setup actions unpack `.tar.xz` and `.zip` files. So
  `commonPackages` adds `curl`, `wget`, the GNU text tools and the archive
  tools.
