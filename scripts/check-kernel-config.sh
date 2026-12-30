#!/usr/bin/env bash
# Weryfikuje efektywną konfigurację kernela wygenerowaną przez Buildroot.
# Użycie: scripts/check-kernel-config.sh <katalog-output-Buildroot>
set -euo pipefail

OUT_DIR="${1:-}"
if [[ -z "$OUT_DIR" || ! -d "$OUT_DIR/build" ]]; then
  echo "Użycie: $0 <katalog-output-Buildroot>" >&2
  exit 2
fi

# Buildroot package linux-custom owns the target kernel source tree.
# Do not discover kernels by globbing every linux-* directory: firmware and
# linux-headers packages may also contain Makefiles with kernel-like version
# fields, causing false positives.
KERNEL_DIR="$OUT_DIR/build/linux-custom"
KERNEL_MAKEFILE="$KERNEL_DIR/Makefile"
KERNEL_CONFIG="$KERNEL_DIR/.config"

if [[ ! -s "$KERNEL_MAKEFILE" ]]; then
  echo "BŁĄD: nie znaleziono Makefile źródeł kernela: $KERNEL_MAKEFILE" >&2
  exit 1
fi

version=$(awk -F= '/^VERSION[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$KERNEL_MAKEFILE")
patchlevel=$(awk -F= '/^PATCHLEVEL[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$KERNEL_MAKEFILE")
sublevel=$(awk -F= '/^SUBLEVEL[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$KERNEL_MAKEFILE")
kernel_version="$version.$patchlevel.$sublevel"

if [[ "$kernel_version" != "7.3.10" ]]; then
  echo "BŁĄD: oczekiwano Linux 7.3.10 w $KERNEL_DIR, znaleziono: $kernel_version" >&2
  exit 1
fi

[[ -s "$KERNEL_CONFIG" ]] || { echo "BŁĄD: brak efektywnego $KERNEL_CONFIG" >&2; exit 1; }

grep -Fq '# Linux/arm64 7.3.10 Kernel Configuration' "$KERNEL_CONFIG" || {
  echo "BŁĄD: .config nie został wygenerowany dla Linux/arm64 7.3.10" >&2
  head -n 5 "$KERNEL_CONFIG" >&2
  exit 1
}

required=(
  CONFIG_ARCH_SUNXI=y
  CONFIG_EXT4_FS=y
  CONFIG_EXFAT_FS=y
  CONFIG_ZRAM=y
  CONFIG_DRM_SUN4I=y
  CONFIG_DRM_PANFROST=m
  CONFIG_RTW88_8821CS=m
)
for option in "${required[@]}"; do
  if ! grep -Fxq "$option" "$KERNEL_CONFIG"; then
    echo "BŁĄD: brak wymaganej opcji w efektywnej konfiguracji: $option" >&2
    exit 1
  fi
done

echo "OK: źródła kernela: Linux $kernel_version ($KERNEL_DIR)"
echo "OK: efektywna konfiguracja: $KERNEL_CONFIG"
echo "OK: H700, ext4, exFAT, zram, DRM/Panfrost i RTL8821CS są skonfigurowane."
