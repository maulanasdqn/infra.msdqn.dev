#!/usr/bin/env bash
set -euo pipefail

disk=/dev/disk/by-id/nvme-SKHynix_HFS512GEM4X182N_5DD7N576114108U5V
repo=$(cd "$(dirname "$0")/../../.." && pwd)
host=legion-go-s

export NIX_CONFIG="experimental-features = nix-command flakes"

if [ "$(id -u)" != 0 ]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

if [ ! -e "$disk" ]; then
  echo "Target disk $disk not found. Wrong machine?" >&2
  exit 1
fi

if ! ping -c1 -W3 cache.nixos.org >/dev/null 2>&1; then
  echo "No network. Connect Wi-Fi first (nmtui)." >&2
  exit 1
fi

echo
echo "This ERASES $disk ($(lsblk -dno SIZE,MODEL "$disk"))."
echo "The SD card and USB stick are not touched."
answer=${INSTALL_CONFIRM:-}
if [ -z "$answer" ]; then
  read -r -p "Type ERASE to continue: " answer
fi
[ "$answer" = ERASE ] || { echo "Aborted."; exit 1; }

nix run --inputs-from "$repo" disko -- --mode destroy,format,mount --yes-wipe-all-disks --flake "$repo#$host"

mkdir -p /mnt/tmp
TMPDIR=/mnt/tmp nixos-install --flake "$repo#$host" --no-root-passwd --no-channel-copy --max-jobs 2 --cores 8
rm -rf /mnt/tmp

if [ -t 0 ]; then
  echo
  echo "Set a password for user deck (desktop lock screen, TTY login):"
  nixos-enter --root /mnt -c 'passwd deck'
else
  echo "No terminal: deck has no password yet. After boot run: sudo passwd deck"
fi

mkdir -p /mnt/home/deck
cp -a "$repo" /mnt/home/deck/infra.msdqn.dev
nixos-enter --root /mnt -c 'chown -R deck:users /home/deck'

echo
echo "Installed. Remove the USB stick and run: reboot"
