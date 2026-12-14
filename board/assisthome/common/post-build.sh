#!/bin/sh
set -eu
TARGET="$1"
mkdir -p "$TARGET/data"
echo "LABEL=data /data ext4 defaults,noatime 0 2" >> "$TARGET/etc/fstab"
