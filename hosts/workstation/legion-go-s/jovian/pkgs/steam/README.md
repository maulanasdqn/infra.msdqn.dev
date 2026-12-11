# hosts/workstation/legion-go-s/jovian/pkgs/steam

Builds `jovianPackages.steam-unwrapped`, `jovianPackages.steam` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `fhsenv.nix`

- upstream line 1, at `{`:

  > A wrapped version of Steam with shims to satisfy the SteamOS-only
  > dependencies of the Steam Deck UI

- upstream line 12, at `platformArgs ? "-steamdeck -pipewire",`:

  > We need to add this flag when Steam is started directly (e.g., desktop mode)
  > so we have the correct client version. This is important even for desktop
  > use because only the Steam Deck branch of the client has the new on-screen
  > keyboard that's summoned with STEAM + X.

- upstream line 49, at `extraBwrapArgs = (args.extraBwrapArgs or [ ]) ++ [`:

  > Force using host /tmp so gamescope-session can find the magic files

### `unwrapped.nix`

- upstream line 1, at `{ steam-unwrapped', fetchurl }:`:

  > pkgs/games/steam/steam.nix with the Steam Deck client fat bootstrap
  >
  > This allows the Steam Deck UI to start on a fresh installation
  > (i.e., have not launched Steam at all before).
