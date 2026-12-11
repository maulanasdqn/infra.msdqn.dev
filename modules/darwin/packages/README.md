# Darwin system packages

`default.nix` puts a few tools in the Mac system profile
(`/run/current-system/sw`): git, curl, wget, gh, glab and `clan-cli`.

Everything else, including Claude Code, comes from the shared home config
(`../../home/shared.nix`), the same on every computer. Claude Code was also
listed here until 2026-12-11; both entries resolved to the same store path,
so removing this one changed nothing on `PATH` except which profile holds it.
