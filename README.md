# RG40XXH-OS

Lekki system operacyjny dla konsoli **Anbernic RG40XXH** (Allwinner H700,
4× Cortex-A53, Mali-G31 MP2, 1 GB RAM, WiFi/BT RTL8821CS), zbudowany jako
**drzewo zewnętrzne Buildroot** (`BR2_EXTERNAL`).

Inspiracje i źródła:

| Projekt | Co przejęto |
|---|---|
| [ROCKNIX](https://github.com/ROCKNIX/distribution) | patche jądra H700, DTS RG40XXH, konfiguracja jądra i U-Boot, sterownik `rocknix-joypad`, mapowanie przycisków |
| [dArkOS](https://github.com/christianhaitian/darkos) | schemat OTA (test łączności → manifest → pobranie → kod 187), skrypty startowe i skróty klawiszowe |
| muOS | minimalizm: BusyBox init, brak X11/Wayland, bezpośredni potok DRM/KMS |
| KNULLI | ustawienia RetroArch dla H700, integracja PortMastera |

## Składniki

| Komponent | Wersja |
|---|---|
| Buildroot | 2026.11 |
| Jądro Linux | 7.3.10 + patche H700 z ROCKNIX |
| U-Boot | 2026.10 (+ defconfigi LPDDR3/LPDDR4 z ROCKNIX) |
| Trusted Firmware-A | v2.12 (`sun50i_h616`) |
| Toolchain | GCC 15, glibc |
| Mesa | z Buildroot 2026.11, sterownik Gallium **Panfrost** (EGL, GLES, GBM) |
| EmulationStation-DE | 3.5.0 (GLES, SDL2 KMSDRM) |
| RetroArch | 1.22.2 (KMS/EGL/GLES 3.1, ALSA, udev) |
| Rdzenie libretro | 40 rdzeni (lista: `package/libretro-cores/cores.tsv`) |
| PortMaster | 2026.12.16-1557 |

## Wymagania hosta

Linux x86_64 (np. Debian 12/13, Ubuntu 24.04), ok. **40 GB** wolnego miejsca,
8 GB RAM lub więcej. Pakiety:

```
sudo apt install build-essential gcc g++ make git wget cpio unzip rsync bc \
    file python3 python3-dev libncurses-dev libssl-dev perl patch gzip bzip2 xz-utils
```

## Budowanie

### Debian / Ubuntu – skrypt (zalecane)

```
git clone https://github.com/solaris156/rg40xxh-os.git
cd rg40xxh-os
./scripts/build-debian.sh
```

Skrypt instaluje pakiety hosta (apt przez sudo), pobiera Buildroot 2026.11
(z weryfikacją SHA256), dobiera liczbę zadań do ilości RAM i buduje obraz w
`~/rg40xxh-build/output/images/`. Przerwanie: Ctrl+C, wznowienie: to samo
polecenie. Opcje: `./scripts/build-debian.sh --help` (m.in. `-j N`,
`--download-only`, `--menuconfig`, `--clean`). Wymagania: ok. 80 GB wolnego
miejsca, min. 8 GiB RAM (zalecane 16 GiB), uruchamianie jako zwykły użytkownik.

### Ręcznie

```
wget https://buildroot.org/downloads/buildroot-2026.11.tar.xz
tar xf buildroot-2026.11.tar.xz
cd buildroot-2026.11
make BR2_EXTERNAL=/home/ubuntu/rg40xxh-os rg40xxh_defconfig
make
```

Pierwsze budowanie trwa kilka godzin (toolchain, Mesa, FFmpeg, ES-DE,
RetroArch i 40 rdzeni). Wynik w `output/images/`:

- `rg40xxh-os.img` – obraz karty SD,
- `rg40xxh-os.img.xz` + `rg40xxh-os.sha256` – wersja do dystrybucji,
- `ota/` – paczka aktualizacji OTA i `latest.txt` (patrz `docs/OTA.md`).

Przydatne opcje:

```
RG40XXH_OS_VERSION=20261222 make        # numer wersji (domyślnie data budowania)
make menuconfig                         # menu "External options" -> pakiety RG40XXH-OS
make linux-menuconfig                   # konfiguracja jądra
make BR2_JLEVEL=8                       # liczba wątków
```

## Wgrywanie na kartę SD

```
xz -dk rg40xxh-os.img.xz
sudo dd if=rg40xxh-os.img of=/dev/sdX bs=4M conv=fsync status=progress
```

albo balenaEtcher / Raspberry Pi Imager (plik `.img.xz` bezpośrednio).

## Układ karty SD

| Obszar | System plików | Zawartość |
|---|---|---|
| 8 KiB | – | `u-boot-sunxi-with-spl.bin` (SPL + ATF BL31 + U-Boot) |
| p1, 128 MiB | vfat `BOOT` | `Image`, `*.dtb`, `extlinux/extlinux.conf` |
| p2, 2 GiB | ext4 `ROOTFS` | system (aktualizowany przez OTA) |
| p3, reszta karty | exFAT `ROMS` | tworzona przy **pierwszym uruchomieniu**: ROMy, BIOS-y, zapisy, konfiguracja |

Partycja `ROMS` montowana jest w `/userdata` (`/roms` → `/userdata/roms`):

```
roms/<system>/      ROMy (katalogi zgodne z ES-DE, lista: rom-dirs.txt)
roms/ports/         PortMaster i porty
bios/               BIOS-y (system_directory RetroArch)
saves/ states/ screenshots/
system/             konfiguracja: ES-DE/, .config/retroarch/, wifi/, logs/, rg40xxh.conf
```

## Pierwsze uruchomienie

1. Skrypt `rg40xxh-firstboot` tworzy partycję `ROMS` na wolnym miejscu karty
   i formatuje ją (exFAT; `DATA_FS=ext4` w `/etc/rg40xxh.conf` zmienia typ).
2. Kopiowane są domyślne konfiguracje z `/usr/share/rg40xxh/defaults/`
   (istniejące pliki użytkownika nie są nadpisywane).
3. Rozpakowywany jest PortMaster do `roms/ports/`.
4. Startuje ES-DE (język polski, motyw Linear).

**Panel v2:** jeśli ekran jest czarny lub obraz zniekształcony, zmień na
partycji BOOT w `extlinux/extlinux.conf` linię `FDT` na
`/sun50i-h700-anbernic-rg40xx-h-v2-panel.dtb` (lub w systemie: `rg40xxh-panel v2`).

## WiFi (RTL8821CS)

Sterownik `rtw88_8821cs` (w jądrze) + firmware `rtw88` z `linux-firmware`.
Na komputerze edytuj `ROMS/system/wifi/wpa_supplicant.conf`:

```
network={
	ssid="NazwaSieci"
	psk="HasloSieci"
}
```

Po restarcie `S35wifi` uruchamia `wpa_supplicant`, `udhcpc` i synchronizację
czasu (NTP). Oszczędzanie energii WiFi jest wyłączone (stabilność rtw88).
SSH (dropbear, użytkownik `root`, hasło `rg40xxh`) włącza `SSH_ENABLED=yes`
w `ROMS/system/rg40xxh.conf`.

## Przyciski i skróty

Wbudowany pad obsługuje sterownik `rocknix-joypad` (urządzenie
`H700 Gamepad`). Mapowania: `overlay/usr/share/retroarch/autoconfig/udev/H700 Gamepad.cfg`
(RetroArch), `defaults/es_input.xml` (ES-DE), `gamecontrollerdb.txt` (SDL2/porty).

| Skrót | Działanie |
|---|---|
| VOL+ / VOL− | głośność |
| MENU + VOL+ / VOL− | jasność ekranu |
| POWER (krótko) | uśpienie / wybudzenie |
| MENU + START (2 s) | wymuszone zamknięcie emulatora/portu |
| MENU + X | menu RetroArch |
| MENU + START | wyjście z gry (RetroArch) |
| MENU + R1 / L1 | zapis / wczytanie stanu |
| MENU + ← / → | zmiana slotu stanu |
| MENU + R2 / L2 | przewijanie do przodu / cofanie |
| MENU + B | zrzut ekranu |
| MENU + A | pauza |

## HDMI

Reguła udev (`90-rg40xxh.rules`) wywołuje `rg40xxh-hdmi hotplug` przy
podłączeniu kabla: dźwięk przełączany jest na kartę HDMI (dmix w
`/run/rg40xxh/asound.conf`, do którego prowadzi `/etc/asound.conf`), panel
LCD jest wygaszany, a ES-DE uruchamiany ponownie w rozdzielczości telewizora.
Podczas gry w RetroArch zmiana zostaje zastosowana po wyjściu z gry.

## Pamięć RAM (cel: > 800 MB wolnego)

- brak X11/Wayland/systemd/PulseAudio – BusyBox init, ALSA dmix,
- ES-DE z `DEINIT_ON_LAUNCH` (zwalnia pamięć GPU i tekstury przed grą),
  `MaxVRAM=128`, wyłączone filmy motywu,
- zram 384 MiB (lz4), `vm.swappiness`, `cma=64M`,
- skrypt ES-DE `game-start` czyści cache stron i ustawia governor `performance`,
- usługi (SSH, WiFi) startują tylko gdy są skonfigurowane.

## Aktualizacje OTA

Opis w [`docs/OTA.md`](docs/OTA.md). W ES-DE: system **Ports →
„Aktualizacja systemu”**; z konsoli: `rg40xxh-update check|install`.
Przed publikacją ustaw własny `OTA_URL` w `overlay/etc/rg40xxh.conf`.

## Struktura repozytorium

```
external.desc / external.mk / Config.in   definicja drzewa BR2_EXTERNAL (nazwa: RG40XXH)
configs/rg40xxh_defconfig                 główna konfiguracja Buildroot
board/anbernic/rg40xxh/
  dts/allwinner/                          DTS RG40XXH (+ wariant panelu v2) z ROCKNIX
  linux.config, linux-fragment.config     konfiguracja jądra (ROCKNIX H700 + dodatki)
  patches/linux/                          patche jądra H700 z ROCKNIX (+ linux.hash)
  patches/uboot/                          patche U-Boot (defconfig LPDDR4, AXP717) + uboot.hash
  extlinux.conf, genimage.cfg             rozruch i układ obrazu
  post-build.sh, post-image.sh            skrypty Buildroot
package/
  rg40xxh-system/                         hotkeyd (C), firstboot, HDMI, głośność, OTA, frontend
  rocknix-joypad/                         moduł jądra pada H700
  emulationstation-de/ freeimage/         frontend ES-DE i jego zależność
  retroarch/ retroarch-assets/ libretro-core-info/
  libretro-cores/ + libretro-*/           40 rdzeni (generowane z cores.tsv)
  portmaster/                             PortMaster
overlay/                                  skrypty init, udev, profile, konfiguracje domyślne
scripts/gen-libretro-cores.py             generator receptur rdzeni
scripts/mkota.sh                          tworzenie paczki OTA
docs/OTA.md                               opis aktualizacji
```

## Aktualizacja rdzeni libretro

1. Zmień commit w `package/libretro-cores/cores.tsv`.
2. Pobierz źródła i przelicz sumy:
   `LIBRETRO_DL_DIR=/ścieżka/dl python3 scripts/gen-libretro-cores.py`
3. Sprawdź: `make libretro-<nazwa>-rebuild`.

## Sumy kontrolne

Każdy pakiet pobierany z sieci ma plik `.hash` (sumy SHA256 policzone lokalnie
z pobranych archiwów). Jądro i U-Boot mają sumy w
`board/anbernic/rg40xxh/patches/{linux,uboot}/` (`BR2_GLOBAL_PATCH_DIR`).

## Licencje

Skrypty i receptury tego repozytorium: GPL-2.0-or-later. Komponenty
zachowują własne licencje (`make legal-info`). Patche jądra, DTS i
`rocknix-joypad` pochodzą z projektu ROCKNIX (GPL-2.0). Część rdzeni
libretro ma licencje niekomercyjne (np. MAME 2003-Plus, snes9x, PicoDrive) –
sprawdź przed redystrybucją obrazu.
