# hosts/workstation/legion-go-s/jovian/pkgs/gamescope-session

Builds `jovianPackages.gamescope-session` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 34, at `mangoapp = mangohud.override { lowerBitnessSupport = false; };`:

  > we only really need mangoapp here, not the layers, so don't waste time on 32-bit ones

- upstream line 56, at `external = [ "gamescope" ];`:

  > use the wrapper

- upstream line 90, at `prologue = "${writeText "start-gamescope-session-prologue" ''`:

  > Import user PATH into the environment to be able to start third party tools

- upstream line 164, at `installPhase = ''`:

  > Largely copied from upstream
