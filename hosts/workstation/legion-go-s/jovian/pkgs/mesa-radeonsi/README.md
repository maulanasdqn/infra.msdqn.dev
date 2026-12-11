# hosts/workstation/legion-go-s/jovian/pkgs/mesa-radeonsi

Builds `jovianPackages.mesa-radeonsi` (see `../../overlay.nix`).

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `default.nix`

- upstream line 28, at `nativeBuildInputs = mesa.nativeBuildInputs ++ [ mesa.cross_tools ];`:

  > Mesa 26.1 depends on normal libclc, but nixpkgs Mesa is now at 26.2,
  > which uses mesa-libclc, and normal libclc is gone.
  > Since we only need libclc to build mesa-clc, just yoink it from
  > the host (nixpkgs flavored) Mesa - it works well enough.

- upstream line 34, at `postFixup = lib.replaceString "$opencl/lib/libRusticlOpenCL.so" "" mesa.postFixup;`:

  > inherit fixups so we get correct paths in EGL driver/Vulkan layer manifests,
  > but fix up the fixup so we don't patchelf a thing we don't have

- upstream line 42, at `mesonFlags = [`:

  > See https://github.com/Jovian-Experiments/PKGBUILDs-mirror/blob/jupiter-main/mesa-radeonsi/PKGBUILD

- upstream line 63, at `"-D libgbm-external=true"`:

  > Jovian: build with our libgbm
