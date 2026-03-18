#!/bin/sh

if [ "$fstype" != bcachefs ]; then
    return 0
fi

dev="${root#block:}"
unlock_tries="${bcachefs_unlock_tries:-10}"

if bcachefs unlock -c "$dev" >/dev/null 2>&1; then
    info "Please unlock $dev:"

    local i=1
    while [ $i -le "$unlock_tries" ]; do
        if bcachefs unlock "$dev" && keyctl link @u @s; then
          	info "$dev successfully unlocked"
          	return 0
        fi
        i=$((i + 1))
    done

    die "maximum number of tries exceeded for $dev"
fi
