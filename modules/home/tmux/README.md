# tmux

`hm.nix` enables tmux with sensible, yank and resurrect, plus the
`tmux-startup` script (`t` alias) that creates the fixed project sessions.
`keybindings.nix` and `theme.nix` add to `extraConfig`. `default.nix` wraps
`hm.nix` in `home-manager.users.<name>` for the servers and WSL; the
computers get it through `../shared.nix`.

Copy mode pipes the selection to `pbcopy` on macOS and to `wl-copy` on Linux
(from `wl-clipboard`, which `../packages/dev.nix` installs there). Until
2026-12-11 it was `pbcopy` everywhere, which does not exist on Linux.

The order inside `tmux.conf` is: `hm.nix`'s own block (`mkBefore`), the
keybindings, the theme, then continuum. That was the order while each file
wrapped itself in `home-manager.users`; as plain modules the definitions
merge the other way round, so `hm.nix` uses `mkBefore` and imports
`theme.nix` before `keybindings.nix`. The Macs' `tmux.conf` stayed
byte-identical across that change.

## persistence.nix

Sessions, windows, panes and their working directories survive leaving tmux,
killing the server and rebooting. tmux-resurrect saves the layout to
`~/.tmux/resurrect/`, and tmux-continuum saves it every 5 minutes and
restores it automatically when a new tmux server starts.

**Why continuum is not in `plugins`.** Continuum's auto-save works by adding a
`#(continuum_save.sh)` call to `status-right`. home-manager writes the
`plugins` block before `extraConfig`, so the theme's `set -g status-right`
overwrote that hook and nothing was ever saved. `persistence.nix` loads
continuum with `lib.mkAfter`, after the theme, so the hook survives. Do not set
`status-right` in anything that loads later than this.

Manual save/restore: `prefix + C-s` / `prefix + C-r`.

## True colour

`terminal-overrides` marks both `xterm-256color` and `xterm-ghostty` (Ghostty's
`TERM`) as RGB-capable, so nvim and the Rose Pine theme get 24-bit colour
inside tmux.
