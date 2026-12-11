# herdr-bin

Herdr's CLI from upstream's release binary
(`github.com/herdrdev/herdr/releases`, `herdr-linux-aarch64`), statically
linked. `modules/home/herdr/hm.nix` uses it only where the package set has
no `herdr`: the proot phones, which build from nixpkgs 25.11. Everywhere
else nixpkgs' `herdr` is used.

nixpkgs' own build cannot be reused there. Building it from source on 25.11
needs `zig_0_16` and other helpers 25.11 lacks, and unstable's cached binary
links glibc 2.42, which misbehaves under proot (see
`hosts/android/honor/README.md`). The static binary has no glibc to break;
`herdr --version` and `--help` ran under proot on the POCO M4 Pro before it
was packaged.

Keep `version` equal to nixpkgs' `herdr` on the computers, so every machine
runs the same release: bump it and the `hash` together after a
`nix flake update`. Shell completions are generated from the binary at build
time when the build machine can run it.
