#!/usr/bin/env bash
# =============================================================================
# post-image.sh - składa finalny obraz karty SD (rg40xxh-os.img) z użyciem
# genimage. Argumenty: $1 = BINARIES_DIR, $2... = BR2_ROOTFS_POST_SCRIPT_ARGS
# =============================================================================
set -euo pipefail

BOARD_DIR="$(dirname "$0")"
BINARIES_DIR="${1:-${BINARIES_DIR}}"
GENIMAGE_CFG="${BOARD_DIR}/genimage.cfg"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"

echo ">>> RG40XXH OS: składanie obrazu karty SD"

# extlinux.conf musi być w podkatalogu extlinux/ na partycji BOOT
mkdir -p "${BINARIES_DIR}/extlinux"
install -m 0644 "${BOARD_DIR}/extlinux.conf" "${BINARIES_DIR}/extlinux/extlinux.conf"

for f in Image u-boot-sunxi-with-spl.bin rootfs.ext4 \
         sun50i-h700-anbernic-rg40xx-h.dtb \
         sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb; do
	if [ ! -e "${BINARIES_DIR}/${f}" ]; then
		echo "BŁĄD: brak ${BINARIES_DIR}/${f}" >&2
		exit 1
	fi
done

rm -rf "${GENIMAGE_TMP}"
genimage \
	--rootpath "${TARGET_DIR}" \
	--tmppath "${GENIMAGE_TMP}" \
	--inputpath "${BINARIES_DIR}" \
	--outputpath "${BINARIES_DIR}" \
	--config "${GENIMAGE_CFG}"

# Skompresowana wersja do dystrybucji + sumy kontrolne
xz -T0 -6 -k -f "${BINARIES_DIR}/rg40xxh-os.img"
( cd "${BINARIES_DIR}" && sha256sum rg40xxh-os.img rg40xxh-os.img.xz > rg40xxh-os.sha256 )

# Paczka OTA "full" (kernel + dtb + rootfs w formie tar.xz) - patrz docs/OTA.md
if [ -x "${BOARD_DIR}/../../../scripts/mkota.sh" ]; then
	"${BOARD_DIR}/../../../scripts/mkota.sh" "${BINARIES_DIR}" "${TARGET_DIR}" || \
		echo "UWAGA: nie udało się utworzyć paczki OTA (nie przerywam)"
fi

echo ">>> Gotowe: ${BINARIES_DIR}/rg40xxh-os.img"
echo ">>> Wgraj na kartę: sudo dd if=rg40xxh-os.img of=/dev/sdX bs=4M conv=fsync status=progress"
