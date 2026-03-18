#!/bin/sh

type getarg >/dev/null 2>&1 || . /lib/dracut-lib.sh

bcachefs_check_complete() {
    local _rootinfo _dev
    _dev="${1:-/dev/root}"
    [ -e "$_dev" ] || return 0
    _rootinfo=$(udevadm info --query=property "--name=$_dev" 2>/dev/null)
    if strstr "$_rootinfo" "ID_FS_TYPE=bcachefs"; then
        info "Checking, if bcachefs device complete"
        mount -o ro "$_dev" /tmp >/dev/null 2>&1 || return $?
        umount "$_dev" >/dev/null 2>&1
    fi
    return 0
}

bcachefs_check_complete "$1"
