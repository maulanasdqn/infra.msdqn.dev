# hosts/workstation/legion-go-s/jovian/modules

Entry point of the vendored Jovian NixOS module tree, imported by `hosts/workstation/legion-go-s`. `default.nix` imports every sub-tree and asserts the NixOS release is new enough.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `decky-loader.nix`

- upstream line 90, at `systemd.services.decky-loader = {`:

  > As of 2023/07/16, the Decky Loader needs to run as root, even if you never
  > use plugins that require it. It setuid's to the unprivileged user to
  > run plugins. Running as non-root is unsupported and currently breaks:
  >
  > <https://github.com/SteamDeckHomebrew/decky-loader/issues/446#issuecomment-1637177368>
