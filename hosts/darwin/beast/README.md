# beast — Apple M5

10 cores (4 performance + 6 efficiency), **16 GB RAM**, macOS 26.

Nothing but its names is host-specific. Nix build parallelism used to be set
here; it is now shared by every Mac in `../../../modules/nix.nix` (see
`../../../modules/README.md`).

## Not enabled: the Linux builder

`determinateNix.nixosVmBasedLinuxBuilder` would let this Mac build
`x86_64-linux` closures locally instead of on the VPS. It is deliberately off —
the VM wants several GB of RAM this machine does not have. The Hostinger VPS
builds its own system instead (see `../../vps/hostinger/README.md`).
