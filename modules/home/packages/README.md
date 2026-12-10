# Packages

| File | Scope |
|---|---|
| `cli.nix` | Shared CLI toolset, no GUI |
| `nixos.nix` | GUI / desktop-only apps |
| `darwin.nix` | macOS-only packages and session variables |

`cli.nix` is imported both by the workstation home config **and** directly by
nix-on-droid (`honor`), so phone and desktop get the same command-line tools.
Keep it free of anything that needs a display server or compiles heavy native
code — see `../neovim/README.md` for why mobile is sensitive to that.

`nixos.nix` is workstation-specific and pulls in the shared CLI set alongside
the desktop applications.

## Work tools in `darwin.nix`

`awscli2`, `kubectl`, `k6`, `uv`, `grpcurl`, `cargo-zigbuild`, `nasm`, `duti`,
`tree-sitter` (the CLI), `go`, `nixfmt` and `opencode` install on every Mac.
They started as MacBook-only (`hosts/darwin/macbook-mrscraper`) and were made
shared on 2026-12-10. The Mac mini had Homebrew copies of `go`, `k6`,
`kubernetes-cli` and `protobuf`; zap removes those, and these take over.

`zig` is not listed: nixpkgs wraps `cargo-zigbuild` with its own `zig` on
`PATH`.

`google-cloud-sdk` replaces the Homebrew `gcloud-cli` cask. It ships `gcloud`,
`gsutil`, `bq`, `docker-credential-gcloud` and `git-credential-gcloud.sh`, and
the cached build is substituted, not compiled. The store copy is read-only, so
`gcloud components install` fails. Add a component with
`(google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.<name> ])`
instead. None of the Macs had components beyond the defaults when it moved.
The cask linked the git helper as `git-credential-gcloud` (git helper name
`gcloud`); this one is `git-credential-gcloud.sh` (helper name `gcloud.sh`).
No Mac's git config named either when it moved.

Three look covered elsewhere but are not:

- `go` is listed unconditionally, and `enableGolang` (set `false` for every
  machine in `config.local.nix`) now adds only `gopls` and the
  `GOPATH`/`GOBIN` session variables. Go's default `GOPATH` is `~/go` anyway.
- `nixfmt` is in the nixvim formatter config, which uses its own store path,
  so it is not on `PATH`.
- `opencode` used to be expected at `~/.opencode/bin` (its curl installer).
  That directory was dropped from `home.sessionPath` on 2026-12-10, because a
  stale curl install there (v1.18.30 on the Mac mini) shadowed this one.
  `~/.opencode` held only that binary and plugin dependencies for opencode 1.x;
  current versions keep config and plugins in `~/.config/opencode`.

## Browsers

Helium (packaged locally in `../../../pkgs/helium-browser`) is the only browser.
`../nixos.nix` sets both `BROWSER` and every `xdg.mimeApps` http/html handler
to `helium.desktop`. Adding another browser here does not make it the default;
those handlers would have to change too.

## `bear` on darwin

`darwin.nix` overrides nixpkgs' `bear` (4.2.3, nixpkgs 2026-10-16) in two ways.
Without them it does not build on macOS:

- **`postInstall`**: the upstream recipe runs `mv $out/lib/libexec.so`, which is
  the Linux filename. On macOS the preload library is `libexec.dylib`, so the
  install step fails. The override swaps in
  `stdenv.hostPlatform.extensions.sharedLibrary`.
- **`doCheck = false`**: three integration tests fail inside the macOS Nix
  sandbox: `forwards_the_exact_signal_received`,
  `signal_tears_down_build_process_tree` and
  `semantic_print_compilers_does_not_block_on_stdin`. They depend on signals and
  timing, which the sandbox breaks. The unit tests pass.

Remove the override once nixpkgs' `bear` builds on darwin as-is.
