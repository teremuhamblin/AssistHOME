#!/bin/sh
set -eu
DEV=$(blkid -L data 2>/dev/null || true)
[ -n "$DEV" ] && exit 0
DEV=/dev/disk/by-partlabel/data
mkfs.ext4 -L data "$DEV"
