"""Keep health, ammo and money full in the 2005 Resident Evil 4 (Steam 254700).

Offsets and flags come from re4_tweaks 1.9.1 (dllmain/SDK/global.h and
GameFlags.h). The ammo and invulnerability flags only work while that mod is
installed, because it implements them.
"""

import os
import re
import struct
import time

MONEY = 999_999
IMAGE_BASE = 0x400000
IMAGE_SIZE = 0x2000000
GLOBALS_POINTER = re.compile(rb"\xA1(....)\xB9\xFF\xFF\xFF\x7F\x21\x48.\xA1", re.S)

FLAGS_AMMO = 0x60 + 0x8
FLAG_INF_BULLET = 0x400000
FLAGS_HEALTH = 0x60 + 0xC
FLAG_NO_DEATH2 = 0x400
GOLD = 0x4FA8
PLAYER_HP = 0x4FB4
PARTNER_HP = 0x4FB8


class Game:
    def __init__(self, pid):
        self.mem = open(f"/proc/{pid}/mem", "r+b", buffering=0)
        found = {m.group(1) for m in GLOBALS_POINTER.finditer(self.image(pid))}
        if len(found) != 1:
            raise LookupError(f"globals pointer found {len(found)} times")
        self.pointer = struct.unpack("<I", found.pop())[0]

    def image(self, pid):
        data = b""
        with open(f"/proc/{pid}/maps") as maps:
            for line in maps:
                start, end = (int(x, 16) for x in line.split()[0].split("-"))
                readable = line.split()[1].startswith("r")
                if readable and IMAGE_BASE <= start < IMAGE_BASE + IMAGE_SIZE:
                    try:
                        data += self.read(start, end - start)
                    except OSError:
                        pass
        return data

    def read(self, address, size):
        self.mem.seek(address)
        return self.mem.read(size)

    def write(self, address, data):
        self.mem.seek(address)
        self.mem.write(data)

    def set_flag(self, address, flag):
        value = struct.unpack("<I", self.read(address, 4))[0]
        if not value & flag:
            self.write(address, struct.pack("<I", value | flag))

    def refill(self, address):
        current, maximum = struct.unpack("<hh", self.read(address, 4))
        if 0 < current < maximum:
            self.write(address, struct.pack("<h", maximum))
        return maximum > 0

    def apply(self):
        base = struct.unpack("<I", self.read(self.pointer, 4))[0]
        if not base:
            return False
        self.set_flag(base + FLAGS_AMMO, FLAG_INF_BULLET)
        self.set_flag(base + FLAGS_HEALTH, FLAG_NO_DEATH2)
        if not self.refill(base + PLAYER_HP):
            return False
        self.refill(base + PARTNER_HP)
        if struct.unpack("<i", self.read(base + GOLD, 4))[0] < MONEY:
            self.write(base + GOLD, struct.pack("<i", MONEY))
        return True


def find_game():
    for pid in filter(str.isdigit, os.listdir("/proc")):
        try:
            with open(f"/proc/{pid}/comm") as comm:
                if comm.read().strip().lower() == "bio4.exe":
                    return int(pid)
        except OSError:
            continue
    return None


def main():
    while True:
        pid = find_game()
        if pid is None:
            time.sleep(5)
            continue
        active = False
        error = None
        try:
            game = Game(pid)
            print(f"attached to RE4, pid {pid}", flush=True)
            while True:
                if game.apply() and not active:
                    active = True
                    print("cheats active", flush=True)
                time.sleep(0.2)
        except (OSError, LookupError, struct.error) as caught:
            error = caught
        print(f"detached: {error}", flush=True)
        time.sleep(3)


if __name__ == "__main__":
    main()
