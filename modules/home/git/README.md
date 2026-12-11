# git

`hm.nix` is the module. Every computer gets it through `../shared.nix`;
`default.nix` wraps it for the servers and WSL. The Legion Go S configured
git inline until 2026-12-11, because the wrapper could not be imported into
its standalone SteamOS home config; `hm.nix` can.

Git LFS (`lfs.enable`) is switched on in `../shared.nix`, not here, so it
reaches every computer but leaves the servers' git config alone.

`home.stateVersion` is < 25.05, so the git module still defaults
`signing.format` to `"openpgp"`. It is set explicitly here to silence the
deprecation warning. No signing key is configured, so the setting is inert —
it exists purely to keep the build output clean.
