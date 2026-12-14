# Resident Evil 4 (2005) cheats

`re4-cheat.service` waits for `bio4.exe` (Steam 254700) and, while it runs,
keeps Leon's and the partner's health full, stops ammo from going down, makes
the player invulnerable and keeps at least 999,999 pesetas. The 2023 remake
(`re4.exe`) is not touched.

It writes to the game's memory. The ammo and invulnerability flags are
implemented by the re4_tweaks mod, which is installed by hand in the game's
`Bin32`, so both stop working without it. The kernel's `ptrace_scope` blocks
writing to another program's memory, hence `CAP_SYS_PTRACE`.

Money and items are stored in the save game when you save.

```sh
sudo systemctl stop re4-cheat    # off until the next boot
sudo systemctl start re4-cheat
journalctl -u re4-cheat -f
```

Stopping the service does not clear flags that are already set: restart the
game, or untick them in the mod's F1 menu.
