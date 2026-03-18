#!/bin/sh

check() {
    # if we don't have it installed on the host system,
    # no point in trying to support it in the initramfs.
    require_binaries bcachefs || return 1
    
    if [[ $hostonly ]] || [[ $mount_needs ]]; then
        for fs in "${host_fs_types[@]}"; do
            [[ $fs == "bcachefs" ]] && return 0
        done
        return 255
    fi

    return 0
}

depends() {
	if dracut_module_included "systemd"; then
	    echo udev-rules
	fi
    return 0
}

installkernel() {
    hostonly='' instmods bcachefs
    # Hack for slow machines
    # see https://github.com/dracutdevs/dracut/issues/658
    echo " rd.driver.pre=bcachefs" >"${initdir}/etc/cmdline.d/00-bcachefs.conf"
}

install() {
    inst_hook cmdline 90 "$moddir/parse-cmdline.sh"
    inst_hook pre-mount 90 "$moddir/unlock.sh"
    inst_hook mount 90 "$moddir/mount.sh"

    inst_binary "$(command -v bcachefs)" /sbin/bcachefs
    ln -sf bcachefs /sbin/mount.bcachefs

    # Workaround for 'bcachefs unlock -k session' not working
    # otherwise we would have to unlock the filesystem twice
    inst_binary "$(command -v keyctl)" /sbin/keyctl
    
    if dracut_module_included "systemd"; then
        inst_rules "$moddir/80-bcachefs.rules"
        inst_script "$moddir/bcachefs_finished.sh" /sbin/bcachefs_finished
    fi
}
