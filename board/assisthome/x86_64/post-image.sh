#!/bin/sh
set -eu

BINARIES_DIR="$1"
BOARD_DIR="$(dirname "$0")"
GENIMAGE_CFG="${BOARD_DIR}/genimage.cfg"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"

# GRUB : remplace la configuration par celle du projet
install -D -m 0644 "${BOARD_DIR}/grub.cfg" \
    "${BINARIES_DIR}/efi-part/EFI/BOOT/grub.cfg"

# genimage exige un répertoire temporaire vide
rm -rf "${GENIMAGE_TMP}"

genimage \
    --rootpath "${TARGET_DIR}" \
    --tmppath "${GENIMAGE_TMP}" \
    --inputpath "${BINARIES_DIR}" \
    --outputpath "${BINARIES_DIR}" \
    --config "${GENIMAGE_CFG}"

# Somme de contrôle pour les artefacts de release
( cd "${BINARIES_DIR}" && sha256sum disk.img > disk.img.sha256 )
