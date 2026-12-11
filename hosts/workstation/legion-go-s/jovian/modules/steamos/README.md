# hosts/workstation/legion-go-s/jovian/modules/steamos

`jovian.steamos.*` — generic SteamOS opinions (kernel cmdline, sysctl, zram, earlyoom, bluetooth, automount, CEC). All default to `jovian.steamos.useSteamOSConfig`, which follows `jovian.steam.enable`.

Vendored from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS) at `20fc34cc1c52074b5b04d5755317c8b4dd6703bb` (MIT, see `hosts/workstation/legion-go-s/jovian/COPYING`). See `hosts/workstation/legion-go-s/jovian/README.md` for how the port was made and how to update it.

## Local changes

`boot.nix`, `sysctl.nix` and `bluetooth.nix` differ from upstream. They now
match a live SteamOS 3.9.7 install. The table and the reasons are in
`../../README.md`, under "Local changes". The notes below come from the
upstream files. The `boot.nix` notes about `dcdebugmask` and the `sysctl.nix`
notes about the removed `sched_*` keys describe upstream, not this tree.

## Notes moved out of the `.nix` files

These were source comments upstream. Each is keyed by the line of code it
sat on or above; line numbers refer to the upstream file at the pinned commit.

### `bluetooth.nix`

- upstream line 28, at `hardware.bluetooth.settings = {`:

  > See: https://github.com/Jovian-Experiments/PKGBUILDs-mirror/tree/jupiter-main/bluez

- upstream line 33, at `KernelExperimental = "15c0a148-c273-11ea-b3de-0242ac130004";`:

  > enable experimental LL privacy, experimental offload codecs

### `boot.nix`

- upstream line 28, at `"log_buf_len=4M"`:

  > From grub-steamos in jupiter-hw-support
  >  - https://github.com/Jovian-Experiments/jupiter-hw-support/blob/08fc462bd0ce0f0c198a5aed36c0bf307fcfb326/etc/default/grub-steamos

- upstream line 31, at `"log_buf_len=4M"`:

  > Valve says:
  >
  > We set amdgpu.lockup_timeout in order to control the TDR for each ring
  > 0 (GFX): 5s (was 10s)
  > 1 (Compute): 10s (was 60s wtf)
  > 2 (SDMA): 10s (was 10s)
  > 3 (Video): 5s (was 10s)

- upstream line 39, at `"log_buf_len=4M"`:

  > ttm.pages_min is set to 8GB in units of page size (4096), which is min
  > required for decent gaming performance.
  > amdgpu.sched_hw_submission is set to 4 to avoid bubbles of lack-of work
  > with the default (2).
  > 4 is the maximum that is supported across RDNA2 + RDNA3.
  > Any more results in a hang at startup on RDNA3.

- upstream line 50, at `"amdgpu.dcdebugmask=0x20000"`:

  > it currently causes black/white flashes when showing/hiding planes
  > https://github.com/Jovian-Experiments/jupiter-hw-support/commit/1a2776307a58d065c619d4d7350be6d5a202e991

- upstream line 54, at `];`:

  > Jovian: intentionally not using this one, as many people run
  > setups with LUKS password prompts on fbcon
  > "fbcon=vc:4-6"
  > Jovian: this is Steam Deck specific so it goes into the Deck profile
  > "fbcon=rotate:1"

### `earlyoom.nix`

- upstream line 22, at `services.earlyoom = {`:

  > Match vendor settings: https://github.com/Jovian-Experiments/PKGBUILDs-mirror/blob/holo-main/holo-earlyoom/holo-earlyoom.systemd.conf

### `misc.nix`

- upstream line 44, at `zramSwap = {`:

  > Match vendor settings: https://github.com/Jovian-Experiments/PKGBUILDs-mirror/blob/holo-main/holo-zram-swap-0.1-0/zram-generator.conf

### `sysctl.nix`

- upstream line 30, at `"kernel.sched_cfs_bandwidth_slice_u" = mkDefault 3000;`:

  > From steamos-customizations-jupiter
  > https://github.com/Jovian-Experiments/steamos-customizations-jupiter/commit/bc978e8278ca29a884b1fe70cf2ec9e1e4ba05df

- upstream line 40, at `"net.ipv4.tcp_fin_timeout" = mkDefault 5;`:

  > > This is required due to some games being unable to reuse their TCP ports
  > > if they're killed and restarted quickly - the default timeout is too large.
  >  - https://github.com/Jovian-Experiments/steamos-customizations-jupiter/commit/4c7b67cc5553ef6c15d2540a08a737019fc3cdf1

- upstream line 45, at `"vm.max_map_count" = mkJovianDefault 2147483642;`:

  > > USE MAX_INT - MAPCOUNT_ELF_CORE_MARGIN.
  > > see comment in include/linux/mm.h in the kernel tree.
  >  - https://github.com/Jovian-Experiments/steamos-customizations-jupiter/commit/e21954bb4743635a9c53016def5158469fa6d7a8
