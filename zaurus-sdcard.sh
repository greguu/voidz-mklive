#!/bin/sh
# Write a voidz rootfs tarball to an SD/CF card for the Sharp Zaurus Cxx00 (kexecboot boots /boot/boot.cfg).
# usage: zaurus-sdcard.sh <rootfs.tar.xz> <block device, e.g. /dev/sdX> [ext4|f2fs]
# Needs root, parted, mkfs.ext4 (or mkfs.f2fs for the deprecated f2fs option). ERASES THE DEVICE.
# Default filesystem ext4: /etc/fstab and boot.cfg assume it, and the kernel cannot boot an f2fs
# root (F2FS is a module and there is no initrd).
set -eu
TAR=${1:?rootfs tarball}; DEV=${2:?block device}; FS=${3:-ext4}
[ "$(id -u)" -eq 0 ] || { echo "run as root" >&2; exit 1; }
[ -b "$DEV" ] || { echo "$DEV is not a block device" >&2; exit 1; }
case "$DEV" in *nvme0n1*|*/sda|*/vda) echo "refusing $DEV (looks like a system disk); edit the script if you are sure" >&2; exit 1;; esac
echo "This ERASES $DEV:"; lsblk -o NAME,SIZE,MODEL,MOUNTPOINTS "$DEV"
printf 'type YES to continue: '; read -r a; [ "$a" = YES ] || exit 1
parted -s "$DEV" mklabel msdos mkpart primary 1MiB 100%
sleep 1
P="${DEV}1"; [ -b "$P" ] || P="${DEV}p1"
case "$FS" in
	f2fs) echo "WARNING: the kernel cannot boot an f2fs root (F2FS is a module, no initrd); the device will not boot" >&2; mkfs.f2fs -f -l voidz "$P";;
	ext4) mkfs.ext4 -F -L voidz "$P";;
	*) echo "unknown fs $FS" >&2; exit 1;;
esac
M=$(mktemp -d); mount "$P" "$M"
tar -C "$M" --numeric-owner -xpf "$TAR"
sync; umount "$M"; rmdir "$M"
echo "done: $P holds voidz; insert the card, pick a 'Voidz' entry in kexecboot (see /boot/boot.cfg)"
