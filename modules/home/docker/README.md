# Docker / Colima

`hm.nix` holds the `docker` shell aliases (`dc`, `dps`, `dpsa`, `di`, `dex`,
`dlog`); every computer gets it through `../shared.nix`. `default.nix` is
macOS only: Colima, the Docker CLI, the Colima launchd agent and the
`colima-up` alias. The Linux computers run the Docker daemon from NixOS
(`virtualisation.docker`).

Colima deliberately does **not** start at login — that burns a VM's worth of RAM
every session for something usually idle. Start it on demand:

```sh
colima-up
```

An idle auto-stop launchd agent complements this, shutting the VM down after a
period of inactivity. An idle Colima VM was previously holding ~4 GB.
