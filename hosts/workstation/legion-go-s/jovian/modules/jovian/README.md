# hosts/workstation/legion-go-s/jovian/modules/jovian

Internal plumbing: adds the vendored `overlay.nix` to `nixpkgs.overlays` and holds `jovian.workarounds.*`.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `overlay.nix`

- upstream line 10, at `assertion = lib.versionAtLeast lib.version "23.10";`:

  > Can't use 23.11 here because git versions are tracked as 23.11pre,
  > which is considered to be < 23.11.

### `workarounds.nix`

- upstream line 23, at `makeModulesClosure = x: prev.makeModulesClosure (x // { allowMissing = true; });`:

  > Workaround for modules expected by NixOS not being built
  > (vmw_balloon, among most likely other)
