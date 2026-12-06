# SSH (home)

Client-side SSH config.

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

`raspi`, `msdqn` (the Hostinger VPS) and `legion-go-s` (user `deck`) point at
their Tailscale MagicDNS names under `tail17c1ab.ts.net`, so `ssh raspi`,
`ssh msdqn` and `ssh legion-go-s` work from any network. On macOS the names resolve through the `/etc/resolver` file from
`modules/darwin/services/tailscale.nix`.

All three run Tailscale SSH (`tailscale up --ssh`). While the tailnet ACL uses
`"action": "check"`, a new session prints a login URL and waits for browser
approval.
