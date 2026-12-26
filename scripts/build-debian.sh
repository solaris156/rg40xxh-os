#!/usr/bin/env bash
# =============================================================================
# build-debian.sh - pełna kompilacja RG40XXH-OS na Debianie 12/13 (lub Ubuntu)
#
# Skrypt:
#   1. instaluje pakiety hosta wymagane przez Buildroot (apt, przez sudo),
#   2. pobiera i weryfikuje Buildroot (sha256 z pliku .sign),
#   3. konfiguruje rg40xxh_defconfig w osobnym katalogu wyjściowym,
#   4. dobiera liczbę zadań do ilości RAM (host-llvm/clang ~2,5 GiB na zadanie),
#   5. buduje obraz i pokazuje sumy kontrolne.
#
# Kompilację można przerwać (Ctrl+C) i wznowić tym samym poleceniem -
# Buildroot buduje przyrostowo. Uruchamiaj jako zwykły użytkownik (nie root).
#
# Użycie: scripts/build-debian.sh [opcje]
#   -o, --output DIR     katalog kompilacji         (domyślnie: ~/rg40xxh-build/output)
#   -b, --buildroot DIR  katalog Buildroot          (domyślnie: ~/rg40xxh-build/buildroot-2026.11)
#   -d, --dl-dir DIR     cache pobranych źródeł     (domyślnie: ~/rg40xxh-build/dl)
#   -j, --jobs N         liczba zadań (domyślnie: automatycznie wg RAM i CPU)
#   -v, --version VER    numer wersji systemu       (domyślnie: data)
#       --no-deps        nie instaluj pakietów apt
#       --download-only  tylko pobierz wszystkie źródła (make source)
#       --menuconfig     otwórz menuconfig przed budowaniem
#       --reconfigure    ponownie wczytaj defconfig (nadpisuje lokalne zmiany .config)
#       --clean          usuń katalog kompilacji i zbuduj od zera
#   -h, --help           pomoc
# =============================================================================
# Uruchomiono przez "sh skrypt.sh" (dash)? Przełącz na bash.
if [ -z "${BASH_VERSION:-}" ]; then
        if [ -f "$0" ]; then exec bash "$0" "$@"; fi
        echo "BŁĄD: uruchom skrypt przez bash: bash build-debian.sh" >&2; exit 1
fi
set -euo pipefail

REPO_URL="${RG_REPO_URL:-https://github.com/solaris156/rg40xxh-os.git}"
REPO_BRANCH="${RG_REPO_BRANCH:-feature/rg40xxh-os-initial}"
BR_VERSION="2026.11"
BR_URL="https://buildroot.org/downloads/buildroot-${BR_VERSION}.tar.xz"
DEFCONFIG="rg40xxh_defconfig"
MIN_DISK_GB=80          # toolchain + llvm/clang + Mesa + rdzenie + obraz
GB_PER_JOB=3            # zapas RAM na jedno zadanie kompilacji (clang/ppsspp)

# Szukanie repozytorium: katalog skryptu, jego rodzic, bieżący katalog i jego
# przodkowie, ~/rg40xxh-os. Działa też przy skopiowaniu skryptu poza repo
# oraz przy "curl ... | bash" (wtedy BASH_SOURCE jest puste).
find_ext_dir() {
        local src="${BASH_SOURCE[0]:-}" d cands=()
        if [ -n "$src" ] && [ -f "$src" ]; then
                d="$(cd "$(dirname "$src")" && pwd)"
                cands+=("$d/.." "$d")
        fi
        d="$(pwd)"
        while :; do cands+=("$d" "$d/rg40xxh-os"); [ "$d" = "/" ] && break; d="$(dirname "$d")"; done
        cands+=("${HOME}/rg40xxh-os")
        for d in "${cands[@]}"; do
                if [ -f "$d/configs/${DEFCONFIG}" ] && [ -f "$d/external.desc" ]; then
                        (cd "$d" && pwd); return 0
                fi
        done
        return 1
}
if ! EXT_DIR="$(find_ext_dir)"; then
        EXT_DIR="${HOME}/rg40xxh-os"
        if [ -e "${EXT_DIR}" ]; then
                echo "BŁĄD: ${EXT_DIR} istnieje, ale nie zawiera configs/${DEFCONFIG}." >&2
                echo "      Usuń/przenieś ten katalog albo uruchom skrypt z wnętrza poprawnego repozytorium." >&2
                exit 1
        fi
        command -v git >/dev/null || { sudo apt-get update && sudo apt-get install -y git ca-certificates; }
        printf '\033[1;34m>>> Nie znaleziono repozytorium - klonuję %s do %s\033[0m\n' "${REPO_URL}" "${EXT_DIR}"
        git clone --depth=1 -b "${REPO_BRANCH}" "${REPO_URL}" "${EXT_DIR}" 2>/dev/null \
                || git clone --depth=1 "${REPO_URL}" "${EXT_DIR}" \
                || { echo "BŁĄD: nie udało się sklonować ${REPO_URL}" >&2; exit 1; }
        [ -f "${EXT_DIR}/configs/${DEFCONFIG}" ] \
                || { echo "BŁĄD: sklonowane repozytorium nie zawiera configs/${DEFCONFIG} (sprawdź gałąź: RG_REPO_BRANCH=...)" >&2; exit 1; }
fi
WORK_DIR="${HOME}/rg40xxh-build"
OUT_DIR="${WORK_DIR}/output"
BR_DIR="${WORK_DIR}/buildroot-${BR_VERSION}"
DL_DIR="${BR2_DL_DIR:-${WORK_DIR}/dl}"
JOBS=""
OS_VERSION=""
DO_DEPS=1
DOWNLOAD_ONLY=0
MENUCONFIG=0
RECONFIGURE=0
CLEAN=0

c_info()  { printf '\033[1;34m>>> %s\033[0m\n' "$*"; }
c_warn()  { printf '\033[1;33mUWAGA: %s\033[0m\n' "$*" >&2; }
die()     { printf '\033[1;31mBŁĄD: %s\033[0m\n' "$*" >&2; exit 1; }
usage()   { sed -n '/^# Użycie/,/^# =====/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0; }

while [ $# -gt 0 ]; do
        case "$1" in
                -o|--output)     OUT_DIR="$(realpath -m "$2")"; shift ;;
                -b|--buildroot)  BR_DIR="$(realpath -m "$2")"; shift ;;
                -d|--dl-dir)     DL_DIR="$(realpath -m "$2")"; shift ;;
                -j|--jobs)       JOBS="$2"; shift ;;
                -v|--version)    OS_VERSION="$2"; shift ;;
                --no-deps)       DO_DEPS=0 ;;
                --download-only) DOWNLOAD_ONLY=1 ;;
                --menuconfig)    MENUCONFIG=1 ;;
                --reconfigure)   RECONFIGURE=1 ;;
                --clean)         CLEAN=1 ;;
                -h|--help)       usage ;;
                *) die "nieznana opcja: $1 (zobacz --help)" ;;
        esac
        shift
done

# --- 0. Kontrole wstępne -----------------------------------------------------
[ "$(id -u)" -ne 0 ] || die "nie uruchamiaj jako root - Buildroot tego nie wspiera. Użyj zwykłego konta (sudo jest używane tylko do apt)."
[ -f "${EXT_DIR}/configs/${DEFCONFIG}" ] || die "nie znaleziono ${EXT_DIR}/configs/${DEFCONFIG} - uruchom skrypt z repozytorium rg40xxh-os"
[ "$(uname -m)" = "x86_64" ] || c_warn "host $(uname -m): testowany jest tylko x86_64"
if [ -r /etc/os-release ]; then
        . /etc/os-release
        case "${ID:-} ${ID_LIKE:-}" in
                *debian*|*ubuntu*) c_info "System hosta: ${PRETTY_NAME:-$ID}" ;;
                *) c_warn "system ${PRETTY_NAME:-nieznany} nie jest Debianem - instalacja pakietów może się nie udać" ;;
        esac
fi
case "${EXT_DIR}" in *" "*) die "ścieżka repozytorium zawiera spację (Buildroot tego nie obsługuje): ${EXT_DIR}" ;; esac
case "${OUT_DIR}${BR_DIR}" in *" "*) die "ścieżki kompilacji nie mogą zawierać spacji" ;; esac

# --- 1. Pakiety hosta ------------------------------------------------------
# Wymagane przez Buildroot (manual: "System requirements") + narzędzia używane
# przez nasze skrypty (xz, sha256sum, python3 dla gen-libretro-cores.py).
APT_PKGS=(
        build-essential gcc g++ make binutils patch diffutils findutils
        sed gawk bash perl python3 python3-setuptools
        tar gzip bzip2 xz-utils zstd lzip unzip cpio rsync file bc
        wget curl ca-certificates git
        libncurses-dev pkg-config
        dosfstools mtools fdisk
)
if [ "${DO_DEPS}" -eq 1 ]; then
        missing=()
        for p in "${APT_PKGS[@]}"; do
                dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q "install ok installed" || missing+=("$p")
        done
        if [ ${#missing[@]} -gt 0 ]; then
                c_info "Instalacja pakietów hosta: ${missing[*]}"
                sudo apt-get update
                sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${missing[@]}"
        else
                c_info "Wszystkie pakiety hosta są zainstalowane"
        fi
fi
for t in make gcc g++ patch perl python3 cpio rsync unzip bc file wget git xz; do
        command -v "$t" >/dev/null || die "brak narzędzia '$t' (zainstaluj je lub uruchom bez --no-deps)"
done

# --- 2. Miejsce na dysku i liczba zadań ---------------------------------------
mkdir -p "${WORK_DIR}" "${DL_DIR}" "$(dirname "${OUT_DIR}")"
free_gb=$(df -BG --output=avail "$(dirname "${OUT_DIR}")" | tail -1 | tr -dc '0-9')
[ "${free_gb}" -ge "${MIN_DISK_GB}" ] || c_warn "wolne ${free_gb} GB w $(dirname "${OUT_DIR}"); zalecane min. ${MIN_DISK_GB} GB"

cpus=$(nproc)
mem_gb=$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)
if [ -z "${JOBS}" ]; then
        JOBS=$(( mem_gb / GB_PER_JOB ))
        [ "${JOBS}" -le "${cpus}" ] || JOBS=${cpus}
        [ "${JOBS}" -ge 1 ] || JOBS=1
fi
[[ "${JOBS}" =~ ^[0-9]+$ ]] && [ "${JOBS}" -ge 1 ] || die "nieprawidłowa liczba zadań: ${JOBS}"
c_info "CPU: ${cpus}, RAM: ${mem_gb} GiB -> zadań kompilacji: ${JOBS}"
[ "${mem_gb}" -ge 8 ] || c_warn "mniej niż 8 GiB RAM - kompilacja clang/LLVM może się nie udać; dodaj swap"

# --- 3. Buildroot ------------------------------------------------------------
if [ ! -f "${BR_DIR}/Makefile" ]; then
        tarball="${DL_DIR}/buildroot-${BR_VERSION}.tar.xz"
        if [ ! -f "${tarball}" ]; then
                c_info "Pobieranie Buildroot ${BR_VERSION}"
                wget -q --show-progress -O "${tarball}.part" "${BR_URL}"
                mv "${tarball}.part" "${tarball}"
        fi
        if wget -q -O "${tarball}.sign" "${BR_URL}.sign"; then
                expected=$(awk '/^SHA256:/ {print $2}' "${tarball}.sign")
                actual=$(sha256sum "${tarball}" | awk '{print $1}')
                if [ -n "${expected}" ] && [ "${expected}" != "${actual}" ]; then
                        rm -f "${tarball}"
                        die "niezgodna suma SHA256 archiwum Buildroot (usunięto; uruchom ponownie, aby pobrać jeszcze raz)"
                fi
                [ -n "${expected}" ] && c_info "SHA256 Buildroot zgodna z ${BR_URL}.sign"
        else
                c_warn "nie udało się pobrać ${BR_URL}.sign - pomijam weryfikację sumy"
        fi
        c_info "Rozpakowywanie Buildroot do ${BR_DIR}"
        mkdir -p "${BR_DIR}"
        tar -xf "${tarball}" -C "${BR_DIR}" --strip-components=1
fi
grep -q "BR2_VERSION := ${BR_VERSION}" "${BR_DIR}/Makefile" || \
        c_warn "${BR_DIR} to nie Buildroot ${BR_VERSION} - receptury mogą nie pasować"

# --- 4. Konfiguracja -------------------------------------------------------------
if [ "${CLEAN}" -eq 1 ] && [ -d "${OUT_DIR}" ]; then
        c_info "Usuwanie ${OUT_DIR} (--clean)"
        rm -rf "${OUT_DIR}"
fi
mkdir -p "${OUT_DIR}"
export BR2_DL_DIR="${DL_DIR}"
mkdir -p "${HOME}/.tmp" && export TMPDIR="${HOME}/.tmp"
[ -n "${OS_VERSION}" ] && export RG40XXH_OS_VERSION="${OS_VERSION}"

BR_MAKE=(make -C "${BR_DIR}" O="${OUT_DIR}" BR2_EXTERNAL="${EXT_DIR}")
if [ ! -f "${OUT_DIR}/.config" ] || [ "${RECONFIGURE}" -eq 1 ]; then
        c_info "Wczytywanie ${DEFCONFIG}"
        "${BR_MAKE[@]}" "${DEFCONFIG}"
fi
# Liczba zadań zapisana w .config (make BR2_JLEVEL=... na linii poleceń
# nie jest przekazywany do wszystkich podpakietów, więc ustawiamy go tu).
sed -i "s/^BR2_JLEVEL=.*/BR2_JLEVEL=${JOBS}/" "${OUT_DIR}/.config"
grep -q "^BR2_JLEVEL=" "${OUT_DIR}/.config" || echo "BR2_JLEVEL=${JOBS}" >> "${OUT_DIR}/.config"
"${BR_MAKE[@]}" olddefconfig >/dev/null

[ "${MENUCONFIG}" -eq 1 ] && "${BR_MAKE[@]}" menuconfig

# --- 5. Kompilacja ----------------------------------------------------------------
LOG="${OUT_DIR}/build.log"
start=$(date +%s)
if [ "${DOWNLOAD_ONLY}" -eq 1 ]; then
        c_info "Pobieranie wszystkich źródeł do ${DL_DIR} (log: ${LOG})"
        "${BR_MAKE[@]}" source 2>&1 | tee -a "${LOG}"
        c_info "Źródła pobrane. Kompilacja offline: uruchom skrypt ponownie bez --download-only."
        exit 0
fi

c_info "Kompilacja (log: ${LOG}). Pierwsze budowanie trwa kilka godzin."
c_info "Przerwanie: Ctrl+C; wznowienie: to samo polecenie."
set +e
"${BR_MAKE[@]}" 2>&1 | tee -a "${LOG}"
rc=${PIPESTATUS[0]}
set -e
mins=$(( ( $(date +%s) - start ) / 60 ))

if [ "${rc}" -ne 0 ]; then
        printf '\n'
        c_warn "kompilacja przerwana błędem (kod ${rc}) po ${mins} min. Ostatnie błędy:"
        grep -nE "error:|Error [0-9]|\*\*\* |Killed signal|No space left" "${LOG}" | tail -n 15 >&2 || true
        if grep -q "Killed signal" "${LOG}"; then
                c_warn "zabrakło RAM - uruchom ponownie z mniejszą liczbą zadań, np.: $0 -j $(( JOBS > 2 ? JOBS / 2 : 1 ))"
        fi
        die "pełny log: ${LOG}"
fi

# --- 6. Wynik ----------------------------------------------------------------------
IMG_DIR="${OUT_DIR}/images"
[ -f "${IMG_DIR}/rg40xxh-os.img" ] || die "kompilacja zakończona, ale brak ${IMG_DIR}/rg40xxh-os.img"
c_info "Gotowe w ${mins} min. Pliki w ${IMG_DIR}:"
ls -lh "${IMG_DIR}"/rg40xxh-os.img* "${IMG_DIR}"/rg40xxh-os.sha256 2>/dev/null || true
if command -v sfdisk >/dev/null; then
        c_info "Tablica partycji:"
        sfdisk -l "${IMG_DIR}/rg40xxh-os.img" 2>/dev/null | sed -n '/^Device/,$p' || true
fi
[ -f "${IMG_DIR}/rg40xxh-os.sha256" ] && { c_info "SHA256:"; cat "${IMG_DIR}/rg40xxh-os.sha256"; }
cat <<EOF

Wgrywanie (NA OSOBNĄ KARTĘ - zachowaj kartę z oryginalnym systemem):
  lsblk                                    # ustal urządzenie karty, np. /dev/sdX
  xz -dc ${IMG_DIR}/rg40xxh-os.img.xz | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress
EOF
