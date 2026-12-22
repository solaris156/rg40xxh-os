#!/usr/bin/env bash
# =============================================================================
# post-build.sh - uruchamiany przez Buildroot po zbudowaniu rootfs, przed
# utworzeniem obrazów. $1 = TARGET_DIR
# =============================================================================
set -euo pipefail

TARGET_DIR="$1"
BOARD_DIR="$(dirname "$0")"
BUILD_DATE="$(date -u +%Y%m%d)"
# Wersja systemu: RG40XXH_OS_VERSION z otoczenia lub data budowania
OS_VERSION="${RG40XXH_OS_VERSION:-${BUILD_DATE}}"

echo ">>> RG40XXH OS: post-build (wersja ${OS_VERSION})"

# --- Informacje o wydaniu (używane przez OTA i PortMaster) --------------------
cat > "${TARGET_DIR}/etc/rg40xxh-release" <<REL
RG40XXH_OS_VERSION=${OS_VERSION}
RG40XXH_OS_BUILD_DATE=${BUILD_DATE}
RG40XXH_OS_DEVICE=rg40xxh
RG40XXH_OS_CHANNEL=${RG40XXH_OS_CHANNEL:-stable}
REL

cat > "${TARGET_DIR}/usr/lib/os-release" <<REL
NAME="RG40XXH OS"
ID=rg40xxh-os
ID_LIKE=buildroot
PRETTY_NAME="RG40XXH OS ${OS_VERSION}"
VERSION_ID=${OS_VERSION}
HOME_URL="https://github.com/rg40xxh-os/rg40xxh-os"
REL
ln -sf ../usr/lib/os-release "${TARGET_DIR}/etc/os-release"

# --- Punkty montowania -------------------------------------------------------
# /userdata - partycja danych (p3); /roms -> /userdata/roms (ścieżka oczekiwana
# przez PortMastera i porty, tak jak w dArkOS/ROCKNIX)
mkdir -p "${TARGET_DIR}/boot" "${TARGET_DIR}/userdata"
rm -rf "${TARGET_DIR}/roms"
ln -sfn userdata/roms "${TARGET_DIR}/roms"

# --- ALSA: domyślne urządzenie generowane w locie przez rg40xxh-hdmi ----------
ln -sf ../run/rg40xxh/asound.conf "${TARGET_DIR}/etc/asound.conf"

# --- Dropbear: start kontrolowany przez S50ssh (SSH_ENABLED w rg40xxh.conf) ----
if [ -f "${TARGET_DIR}/etc/init.d/S50dropbear" ]; then
        mkdir -p "${TARGET_DIR}/usr/share/rg40xxh"
        mv -f "${TARGET_DIR}/etc/init.d/S50dropbear" "${TARGET_DIR}/usr/share/rg40xxh/dropbear-init"
fi

# --- Usługi Buildroot, które dublują nasze skrypty init ------------------------
# (WiFi i NTP uruchamia S35wifi tylko gdy jest konfiguracja sieci;
#  S40network zostaje - konfiguruje interfejs lo)
rm -f "${TARGET_DIR}/etc/init.d/S49ntp" "${TARGET_DIR}/etc/init.d/S80dhcp-server"
# Konsola szeregowa zostaje (ttyS0) - getty na tty1 kolidowałby z ES-DE
sed -i '/^tty1::/d' "${TARGET_DIR}/etc/inittab"

# fstab: BOOT montowany tylko do odczytu (OTA przemontowuje na rw)
grep -q '^PARTUUID=52473430-01' "${TARGET_DIR}/etc/fstab" || cat >> "${TARGET_DIR}/etc/fstab" <<FST
PARTUUID=52473430-01    /boot   vfat    ro,noatime,nofail,umask=0022    0       0
FST

# --- Rdzenie libretro: info files muszą być obok rdzeni ------------------------
mkdir -p "${TARGET_DIR}/usr/lib/libretro"

# --- Usunięcie zbędnych plików, które zajmują miejsce ---------------------------
rm -rf "${TARGET_DIR}/usr/share/man" "${TARGET_DIR}/usr/share/doc" \
       "${TARGET_DIR}/usr/share/info" "${TARGET_DIR}/usr/share/gtk-doc" || true

# --- Uprawnienia skryptów z overlay ------------------------------------------
find "${TARGET_DIR}/usr/bin" -name 'rg40xxh-*' -exec chmod 0755 {} +
find "${TARGET_DIR}/etc/init.d" -type f -exec chmod 0755 {} +
chmod 0755 "${TARGET_DIR}/usr/share/rg40xxh/"*.sh 2>/dev/null || true
