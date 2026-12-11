# Legion Go S packages

The SteamOS packages Game Mode runs on: Valve's `neptune` kernel, gamescope
and its session, Steam's FHS environment, steamos-manager, InputPlumber,
powerbuttond, vpower, the HDMI-CEC daemon, Decky Loader and the small helpers
around them.

`overlay.nix` puts them in one scope, `pkgs.steamosPackages`, and
`default.nix` adds that overlay to `nixpkgs.overlays`. Packages inside the
scope find each other by argument name: `gamescope-session` takes
`mangohud` from this scope, not from nixpkgs, so a package here can be in use
through an override even when no store path of it is in the closure.

Every directory here comes from
[Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at
`20fc34cc1c52074b5b04d5755317c8b4dd6703bb`, under the MIT licence in
`COPYING`, which must stay with the code. How the code got here, and how to
take upstream changes, is in the Game Mode section of `../README.md`.

On 2026-12-11 upstream's own names were changed: the helper packages
`jovian-stubs`, `jovian-steam-protocol-handler` and
`jovian-updater-logo-helper` are `steamos-stubs`, `steam-protocol-handler`
and `steam-updater-logo-helper`; the two `jovian.patch` files are
`steam-protocol-handler.patch`; the stubs log as `[steamos-stubs]`;
gamescope-session's hook is `/etc/gamescope-session/pre-start` (nothing
here provides one); and upstream's "Jovian:" notes in patches and READMEs
read "Upstream:". The new store paths rebuilt the Steam environment,
steamos-manager, powerbuttond, steam_notif_daemon, gamescope-session and
`jupiter-hw-support`, not the kernel or gamescope. What still says Jovian
is the credit and licence above and the `Jovian-Experiments` source URLs:
those GitHub repositories are where Valve's code for these packages is
hosted.

None of these is on cache.nixos.org, so the device builds them, the kernel
included. Use `--build-host` on a stronger machine when that is too slow.

## Notes moved out of `overlay.nix`

Upstream's comments, keyed by the package they annotated:

- `linux`: vendor kernel/firmware
- `cecd`: Steam Machine CEC bits
- `gamescope`: Steam session parts
- `xdg-desktop-portal-gamescope`: Steam session app integration
- `steamos-manager`: Steam session OS controls glue
- `powerbuttond`: Steam session input device glue
- `steamdeck-hw-theme`: despite being in jupiter-hw-support, these are
  actually generic
- `holo-session-selection`: session switching glue
- `steamos-stubs`: stubs for the Steam session in fhsenv
- `dmemcg-booster`: desktop VRAM optimizations
