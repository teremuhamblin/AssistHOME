#!/bin/sh
set -eu
TARGET="$1"

mkdir -p "$TARGET/data"

cat > "$TARGET/etc/fstab" <<'EOF'
# <device>                                        <mnt>   <type>  <options>                                     <dump> <pass>
PARTUUID=5a1e0000-0000-4000-8000-000000000003     /data   ext4    defaults,noatime,nofail,x-systemd.device-timeout=30s  0 2
tmpfs                                             /var    tmpfs   mode=0755,nosuid,nodev,size=64M               0 0
tmpfs                                             /tmp    tmpfs   mode=1777,nosuid,nodev,size=64M               0 0
EOF

WANTS="$TARGET/etc/systemd/system/multi-user.target.wants"
mkdir -p "$WANTS"
for u in data-init assisthome; do
    ln -sf "/etc/systemd/system/$u.service" "$WANTS/$u.service"
done
