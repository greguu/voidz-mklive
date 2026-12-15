# voidz-mklive on the Zaurus

Branch `voidz-mklive-v10`. The default base package of `mkrootfs.sh` is `base-system-busybox-zaurus`.

## Rootfs

With qemu-user binfmt registered on the build host (Void: `qemu-user-static`, `xbps-triggers`; other distros:
`qemu-user-static-binfmt`) and root:

    ./mkrootfs.sh -a armv5tel-musl -r /path/to/voidz-packages/hostdir/binpkgs/voidz-packages-v09 \
        -o voidz-zaurus.tar.xz

Without root or binfmt use the container route in `voidz-builder` (`./voidz-build rootfs`): it unpacks the
packages and runs `xbps-reconfigure -fa` under proot + qemu-arm-static (see `tools/rootfs.sh` there).

## SD/CF card

    sudo ./zaurus-sdcard.sh voidz-zaurus.tar.xz /dev/sdX          # f2fs, one partition, ERASES the card

The kexecboot kernel is separate (not part of this release): it reads `/boot/boot.cfg` from the card
(entries for C3100/C3200, C3000, C1000 and a serial-debug entry; one `zImage`, DTB per model).
