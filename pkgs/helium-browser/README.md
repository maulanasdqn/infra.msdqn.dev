# helium-browser

The Helium browser, packaged from its upstream AppImage with
`appimageTools.wrapType2`. The binary is `helium-browser`.

## Desktop entry

The `helium.desktop` shipped in the AppImage runs `Exec=helium` (older
releases used `Exec=AppRun`). Neither name exists on `PATH`, so Plasma and
other launchers fail with "Could not find the program helium".
`substituteInPlace` rewrites both forms to the absolute `helium-browser` path,
which also covers the `--incognito` action.

## Wrapper flags

The `helium-browser` wrapper adds VAAPI flags
(`VaapiVideoDecodeLinuxGL`, `VaapiIgnoreDriverChecks`, `--ignore-gpu-blocklist`,
`--enable-zero-copy`) so video decodes on the AMD iGPU.
