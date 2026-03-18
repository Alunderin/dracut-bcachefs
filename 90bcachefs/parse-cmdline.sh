#!/bin/sh

if [ "$fstype" != bcachefs ]; then
    return 0
fi

bcachefs_subvol=$(getarg bcachefs_subvol=)
bcachefs_unlock_tries=$(getarg bcachefs_unlock_tries=)
rootok=1
