# Herdr

Agent-aware terminal multiplexer written in Rust. Runs alongside tmux — both
are installed; use whichever fits the task.

## Layout

`hm.nix` is a plain home-manager module: the package and the config file.
Every computer and phone gets it through `../shared.nix`. `default.nix` wraps it in
`home-manager.users.<name>` for a host that wants Herdr alone.

The package is nixpkgs' `herdr` where the package set has one, and
`pkgs/herdr-bin`, upstream's static aarch64 Linux binary of the same
version, where it does not: the proot phones build from nixpkgs 25.11,
which predates `herdr`.

## Remote attach

Every host that imports this module has the same `herdr` binary and config, so
a session on another machine is reached over SSH:

```sh
herdr --remote legion-go-s
herdr --remote legion-go-s --session agents
```

The SSH target resolves through the tailnet aliases in `../ssh`.

## Desktop app

On Linux the desktop app and `herdr-core` come from `pkgs/herdr-app`, a
package of the upstream release tarball, installed by
`modules/nixos/mac-apps.nix` on every Linux computer (the Vivobook, the PC
and the Legion Go S). On macOS:

The native macOS app (`Herdr.app`) is not in nixpkgs. It comes from the Homebrew
cask `herdr-app`, declared in `../../darwin/homebrew/default.nix`. The cask
also links a `herdr-app` binary into the Homebrew prefix. The CLI in this
module (`pkgs.herdr`) is separate and keeps its own config here.

The app updates itself. Homebrew only installs it; a newer cask needs a
`nix flake update homebrew-cask`.

When the app adds a remote machine (Settings → Machines), it installs its own
`herdr-core` into `~/.local/bin` on that machine and runs it as a transient
user unit (`hc-serve-*.service`), with linger on. `~/.local/bin` comes first
on `PATH`, so there `hc` and `herdr-core` are that copy, not the Nix one. Seen
on the Vivobook on 2026-12-11, both were 0.1.23.

## Config

`~/.config/herdr/config.toml` is written declaratively by home-manager. Edits
in-place are overwritten on the next switch.

## Keybindings

Prefix is `Ctrl+a` (same as tmux). The bindings mirror the existing tmux
muscle memory:

| Key | Action |
|---|---|
| `prefix + c` | New tab |
| `prefix + n / p` | Next / previous tab |
| `prefix + 1..9` | Jump to tab |
| `prefix + Shift+T` / `Shift+X` | Rename / close tab |
| `prefix + h/j/k/l` | Focus pane left/down/up/right |
| `prefix + Shift+H/J/K/L` | Resize pane (same as tmux) |
| `prefix + \|` | Split vertical |
| `prefix + -` | Split horizontal |
| `prefix + x` | Close pane |
| `prefix + z` | Zoom pane |
| `prefix + [` | Copy mode |
| `prefix + Shift+N` / `Shift+D` | New / close workspace |
| `prefix + w` | Workspace picker |
| `prefix + g` | Session navigator (goto) |
| `prefix + d` | Detach (same as tmux) |
| `prefix + Shift+R` | Reload config |

New panes open in the current pane's directory (`new_cwd = "follow"`), like
tmux's `-c "#{pane_current_path}"`, and use zsh from nixpkgs.

`version_check` is off because Nix pins the version; `herdr update` would fight
the store path. Bump it with `nix flake update` instead.

Both tmux and Herdr use `Ctrl+a`, so don't nest one inside the other. Run
`herdr config check` after editing to validate the file.

## Theme

Uses the built-in `rose-pine` theme to match the rest of the terminal stack
(tmux, Neovim).
