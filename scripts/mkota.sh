#!/usr/bin/env bash
# =============================================================================
# mkota.sh - tworzy paczkę aktualizacji OTA RG40XXH-OS (format: docs/OTA.md)
#
# Użycie: scripts/mkota.sh <BINARIES_DIR> <TARGET_DIR>
# Wynik w <BINARIES_DIR>/ota/:
#   rg40xxh-os-update-<wersja>.tar.xz  - rootfs/ (pliki systemu) + boot/
#   latest.txt                         - VERSION / FILE / SHA256
# Zawartość katalogu ota/ należy opublikować pod adresem OTA_URL (wraz z
# plikiem LICENSE używanym do testu łączności).
# =============================================================================
set -euo pipefail

BINARIES_DIR="$1"
TARGET_DIR="$2"
. "${TARGET_DIR}/etc/rg40xxh-release"
VER="${RG40XXH_OS_VERSION}"
OUT="${BINARIES_DIR}/ota"
STAGE="${OUT}/stage"
NAME="rg40xxh-os-update-${VER}.tar.xz"

rm -rf "${STAGE}"
mkdir -p "${STAGE}/rootfs" "${STAGE}/boot/extlinux"

# Pliki systemu bez katalogów montowanych w trakcie pracy i danych użytkownika.
# /etc/fstab i /etc/rg40xxh.conf są pomijane - zmiany w nich wprowadza update.sh.
tar -C "${TARGET_DIR}" \
	--exclude=./dev --exclude=./proc --exclude=./sys --exclude=./run \
	--exclude=./tmp --exclude=./userdata --exclude=./boot \
	--exclude=./etc/fstab --exclude=./etc/rg40xxh.conf \
	--exclude=./etc/dropbear --exclude=./etc/shadow \
	-cf - . | tar -C "${STAGE}/rootfs" -xf -

cp "${BINARIES_DIR}/Image" "${BINARIES_DIR}"/sun50i-h700-anbernic-rg40xx-h*.dtb "${STAGE}/boot/"
# extlinux.conf nie jest nadpisywany (zachowuje wybór panelu v1/v2)

# Opcjonalny skrypt migracji z katalogu board/
BOARD_DIR="$(dirname "$0")/../board/anbernic/rg40xxh"
[ -f "${BOARD_DIR}/ota-update.sh" ] && cp "${BOARD_DIR}/ota-update.sh" "${STAGE}/update.sh"

rmdir "${STAGE}/boot/extlinux"
tar -C "${STAGE}" -cJf "${OUT}/${NAME}" .
SHA=$(sha256sum "${OUT}/${NAME}" | cut -d' ' -f1)
cat > "${OUT}/latest.txt" <<EOF
VERSION=${VER}
FILE=${NAME}
SHA256=${SHA}
EOF
rm -rf "${STAGE}"
echo ">>> Paczka OTA: ${OUT}/${NAME}"
