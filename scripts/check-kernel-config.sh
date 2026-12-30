#!/usr/bin/env bash
# Weryfikuje efektywną konfigurację kernela wygenerowaną przez Buildroot.
# Użycie: scripts/check-kernel-config.sh <katalog-output-Buildroot>
set -euo pipefail

OUT_DIR="${1:-}"
if [[ -z "$OUT_DIR" || ! -d "$OUT_DIR/build" ]]; then
  echo "Użycie: $0 <katalog-output-Buildroot>" >&2
  exit 2
fi

shopt -s nullglob
matches=()
for makefile in "$OUT_DIR"/build/linux-*/Makefile; do
  [[ -f "$makefile" ]] || continue
  version=$(awk -F= '/^VERSION[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$makefile")
  patchlevel=$(awk -F= '/^PATCHLEVEL[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$makefile")
  sublevel=$(awk -F= '/^SUBLEVEL[[:space:]]*=/ {gsub(/[[:space:]]/, "", $2); print $2; exit}' "$makefile")
  if [[ "$version.$patchlevel.$sublevel" == "7.3.10" ]]; then
    matches+=("${makefile%/Makefile}")
  fi
done

if [[ ${#matches[@]} -ne 1 ]]; then
  echo "BŁĄD: oczekiwano dokładnie jednego drzewa Linux 7.3.10, znaleziono: ${#matches[@]}" >&2
  echo "Dostępne drzewa kernela:" >&2
  printf '  %s\n' "$OUT_DIR"/build/linux-*/Makefile >&2
  exit 1
fi

KERNEL_DIR="${matches[0]}"
KERNEL_CONFIG="$KERNEL_DIR/.config"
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

echo "OK: źródła kernela: Linux 7.3.10"
echo "OK: efektywna konfiguracja: $KERNEL_CONFIG"
echo "OK: H700, ext4, exFAT, zram, DRM/Panfrost i RTL8821CS są skonfigurowane."
