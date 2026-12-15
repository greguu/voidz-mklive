#!/bin/sh
# Write a voidz rootfs tarball to an SD/CF card for the Sharp Zaurus Cxx00 (kexecboot boots /boot/boot.cfg).
# usage: zaurus-sdcard.sh <rootfs.tar.xz> <block device, e.g. /dev/sdX> [f2fs|ext4]
# Needs root, parted, mkfs.f2fs (f2fs-tools) or mkfs.ext4. ERASES THE DEVICE. Default filesystem f2fs
# (matches /etc/fstab and boot.cfg `rootfstype=f2fs`; use ext4 only together with a boot.cfg edit).
set -eu
TAR=${1:?rootfs tarball}; DEV=${2:?block device}; FS=${3:-f2fs}
[ "$(id -u)" -eq 0 ] || { echo "run as root" >&2; exit 1; }
[ -b "$DEV" ] || { echo "$DEV is not a block device" >&2; exit 1; }
case "$DEV" in *nvme0n1*|*/sda|*/vda) echo "refusing $DEV (looks like a system disk); edit the script if you are sure" >&2; exit 1;; esac
echo "This ERASES $DEV:"; lsblk -o NAME,SIZE,MODEL,MOUNTPOINTS "$DEV"
printf 'type YES to continue: '; read -r a; [ "$a" = YES ] || exit 1
parted -s "$DEV" mklabel msdos mkpart primary 1MiB 100%
sleep 1
P="${DEV}1"; [ -b "$P" ] || P="${DEV}p1"
case "$FS" in
	f2fs) mkfs.f2fs -f -l voidz "$P";;
	ext4) mkfs.ext4 -F -L voidz "$P"; echo "NOTE: edit /boot/boot.cfg rootfstype=ext4 and /etc/fstab" >&2;;
	*) echo "unknown fs $FS" >&2; exit 1;;
esac
M=$(mktemp -d); mount "$P" "$M"
tar -C "$M" --numeric-owner -xpf "$TAR"
sync; umount "$M"; rmdir "$M"
echo "done: $P holds voidz; insert the card, pick a 'VoidZ' entry in kexecboot (see /boot/boot.cfg)"
