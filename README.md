This module allows mounting an encrypted bcachefs subvolume as `/`.
This *should* work with both the in-tree kernel module (<6.18) and out-of-tree DKMS module (>=6.16).

Based on [dracut-bcachefs by Colin Gillespie](https://github.com/breavyn/dracut-bcachefs)
and [dracut-hook-bcachefs by Christopher Snowhill](https://github.com/kode54/dracut-hook-bcachefs).

This hasn't been tested with systemd, although the code to support it does exist.
If someone is willing to test this, please let me know how it goes.

## Requirements

Dracut must be able to find the `bcachefs` executable in the system PATH.
If this is not the case, make sure you have `bcachefs-tools` installed.

## Usage

Copy the `90bcachefs` folder to `/usr/lib/dracut/modules.d/` and enable it in the dracut config.

```conf
# /etc/dracut.conf.d/bcachefs.conf
add_dracutmodules+=" bcachefs "
```

Then tell the module where to find the root filesystem through the kernel commandline.

```conf
# kernel cmdline (where you configure this depends on your bootloader)
root=UUID=<external uuid> rootfstype=bcachefs bcachefs_subvol=@
```

- `bcachefs_subvol`: The subdirectory to mount as the filesystem root. Defaults to none.
- `bcachefs_unlock_tries`: Number of unlock tries before dropping into the rescue shell. Defaults to 10.

## Tips

You can get the external UUID of a bcachefs filesystem by using `blkid` or `bcachefs show-super`.

`util-linux`'s experimental `X-mount.subdir` option can be used to mount other subvolumes in fstab.
This is done after switch-root, so you're still free to use Busybox in your initramfs image.

```conf
# /etc/fstab
UUID=<external uuid> /        bcachefs defaults,X-mount.subdir=@     0 1
UUID=<external uuid> /home    bcachefs defaults,X-mount.subdir=@home 0 0
UUID=<external uuid> /var     bcachefs defaults,X-mount.subdir=@var  0 0
UUID=<external uuid> /usr/src bcachefs defaults,X-mount.subdir=@src  0 0
```

You can also still mount the root of the filesystem, e.g. to create new subvolumes or to create snapshots.

```sh
mount /dev/nvme0n1p2 /mnt
bcachefs subvolume create /mnt/@games
umount /mnt
```
