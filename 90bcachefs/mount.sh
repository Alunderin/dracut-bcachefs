#!/bin/sh

if [ "$fstype" != bcachefs ]; then
    return 0
fi

dev="${root#block:}"

case "$dev" in
    /dev/disk/by-uuid/*)
        dev="UUID=${dev##*/}"
        ;;
esac

if [ -n "$bcachefs_subvol" ]; then
    mkdir /bcachefs_root
    bcachefs mount "$dev" /bcachefs_root
	
    real_root="/bcachefs_root/$bcachefs_subvol" 

    if [ ! -d "$real_root" ]; then
    	die "bcachefs_subvol=$bcachefs_subvol does not exist in $dev"
    fi

    mount -o bind "$real_root" /sysroot
else
    bcachefs mount "$dev" /sysroot
fi
