# SSH (home)

Client-side SSH config. `hm.nix` is the module; every computer and phone
gets it through `../shared.nix`, and `default.nix` wraps it for WSL.

The host list is written once. On current home-manager it becomes
`programs.ssh.settings`; home-manager 25.11 (the proot phones) has no
`settings`, so there each host becomes a `matchBlocks` entry with every
option in `extraOptions`. The resulting `~/.ssh/config` has the same lines,
with different blank-line spacing. The Legion Go S
had only a `vivobook` alias of its own until 2026-12-11; it now has the full
list.

## authorized_keys is NOT managed here

Deliberately. home-manager would write `~/.ssh/authorized_keys` as a
`/nix/store` symlink, and sshd's `StrictModes` rejects that with:

```
bad ownership or modes for directory /nix/store
```

Inbound keys are set via `users.users.<name>.openssh.authorizedKeys.keys` in
`../../darwin/default.nix`, which populates
`/etc/ssh/nix_authorized_keys.d/${username}` — read by sshd as root through
`AuthorizedKeysCommand`.

## Tailnet hosts

`raspi`, `msdqn` (the Hostinger VPS), `legion-go-s` (user `deck`), `mac-m4`,
`mac-m5`, `legion` and `vivobook` point at their Tailscale MagicDNS names under
`tail17c1ab.ts.net`, so `ssh <host>` works from any network. On macOS the names
resolve through the `/etc/resolver` file from
`modules/darwin/services/tailscale.nix`.

One alias differs from its tailnet node name: `legion` is a second alias for
`legion-go-s`, kept because Herdr registered the machine under that name.
`vivobook` pointed at `skylalaptop` (user `msdqn`) while the laptop ran
Windows; since the NixOS reinstall on 2026-12-11 it is its own node, user
`ms`.

`mrscraper34` (user `mrscraper34`) is not ours: it belongs to another tailnet
(`tail923739.ts.net`) and is shared into this one, so it keeps that tailnet's
MagicDNS name. The Macs route that domain to MagicDNS with a second
`/etc/resolver` file, see `modules/darwin/services/tailscale.nix`.

Herdr (`hc machine add <host>`) reaches remote machines through these aliases
and runs SSH non-interactively, so it cannot answer a first-connection host
key prompt. The tailnet hosts therefore set `StrictHostKeyChecking accept-new`:
an unknown key is recorded on first use, but a changed key is still refused.

The NixOS hosts, the Vivobook included, and the Macs run Tailscale SSH
(`tailscale up --ssh`). While the
tailnet ACL uses `"action": "check"`, a new Tailscale SSH session prints a
login URL and waits for browser approval.
