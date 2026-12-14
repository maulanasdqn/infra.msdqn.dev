# hosts/workstation/legion-go-s/pkgs/gamescope

Package definition used from `../overlay.nix`.

Taken from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `../COPYING`). See `../README.md` and the Game Mode section of `../../README.md`.

## Version

3.17.1 since 2026-12-14, at the owner's request; Jovian's pin was 3.16.30.1.
`gamescope-session` stays at 3.16.30-2: Valve's 3.17.0-3 package has the same
session scripts, and the one fix it cherry-picks on top of 3.17.0 (`a962a4d`,
screen off during sleep) is already in 3.17.1. The build recipe comes from
nixpkgs, which is at 3.17.0, so its patches apply.

If Game Mode does not start, hold Space while powering on and boot the previous
generation.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 6, at `gamescope'.overrideAttrs (old: rec {`:

  > NOTE: vendoring gamescope for the time being since we want to match the
  >       version shipped by the vendor, ensuring feature level is equivalent.
