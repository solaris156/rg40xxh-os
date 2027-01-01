# NEXUS OS hardware-base integration (RG40XX H)

## Cel

Ta gałąź jest poligonem doświadczalnym dla przeniesienia warstwy sprzętowej RG40XX H do NEXUS OS. Nie jest to scalenie repozytoriów. RG40XXH-OS pozostaje samodzielnym systemem, a NEXUS OS zachowuje własne repozytorium i warstwę funkcjonalną.

## Wstępny audyt źródeł

Na podstawie kodu gałęzi `integration/nexus-os-hardware-base`:

- Repozytorium jest drzewem zewnętrznym Buildroot (BR2_EXTERNAL).
- Defconfig wybiera AArch64/Cortex-A53, Mesa/Panfrost, DRM/KMS, ALSA, firmware RTL8821CS, Wi-Fi i Dropbear.
- DTS `sun50i-h700-anbernic-rg40xx-h.dts` ustawia model `Anbernic RG40XX H`, zgodność `anbernic,rg40xx-h` / `allwinner,sun50i-h700`, aktywuje UART5 i deklaruje pojedynczy GPIO PI7 jako LED.
- DTS panelu v2 jest osobnym wariantem. Nie wolno zakładać, że każdy egzemplarz ma ten sam panel.
- System ma już usługi dla przycisków, głośności, HDMI, suspend, firstboot i aktualizacji. Ich zależności od konkretnego układu partycji i init trzeba oddzielić od sterowników sprzętowych.
- NEXUS OS ma własne drzewo Buildroot i własny defconfig H700. Pierwszym krokiem powinno być przeniesienie/porównanie warstwy board (DTS, kernel config/fragments, U-Boot, firmware, input/power), a nie kopiowanie całego rootfs ani frontendu.

## Istotne ryzyka wykryte w źródłach

1. `configs/rg40xxh_defconfig` wskazuje kernel 7.3.10, natomiast nagłówek `board/anbernic/rg40xxh/linux.config` opisuje konfigurację wygenerowaną dla 7.3.5. Defconfig NEXUS OS na gałęzi `test/paperplane-rg40xxh-integration` również przypina kernel 7.3.5. To oznacza, że nie wolno bezpośrednio mieszać konfiguracji kernela z RG40XXH-OS i NEXUS OS. Trzeba wybrać wspólną wersję bazową (na początek 7.3.5, zgodną z aktualnym NEXUS) albo świadomie odtworzyć konfigurację dla 7.3.10, a następnie sprawdzić wynik `olddefconfig`.
2. README deklaruje 1 GB LPDDR4 i U-Boot LPDDR4, ale nie należy przenosić ustawień pamięci/DRAM do innego wariantu bez weryfikacji fizycznego sprzętu.
3. W DTS widoczny jest UART5 i jeden GPIO opisany jako LED. To nie potwierdza obsługi 16 adresowalnych diod RGB ani protokołu MCU. Do tego potrzebna jest diagnostyka działającego stockmod/muOS i identyfikacja kontrolera.
4. NEXUS OS ma w swoim defconfig włączone `BR2_LINUX_KERNEL_DTB_OVERLAY_SUPPORT=y`; w defconfig RG40XXH-OS nie ma tej opcji. Trzeba porównać, czy NEXUS rzeczywiście potrzebuje overlayów dla paneli/DRAM i przenieść mechanizm tylko razem z poprawnymi bazowymi DTB i symbolami. Nie kopiować samej flagi bez testu `fdtoverlay`.
5. Build workflow uruchamia się automatycznie po pushu tylko na `main` w konfiguracji bazowej. Filtr na gałąź integracyjną został dodany w tej gałęzi, ale GitHub może nie uruchomić workflow push z pliku istniejącego wyłącznie na gałęzi nie-domyślnej. Pierwszą kompilację należy uruchomić ręcznie przez workflow_dispatch, wybierając tę gałąź.
6. Wstępny audyt źródeł nie jest dowodem działania na konsoli. Potrzebny będzie obraz testowy, kontrola sumy i test na fizycznym urządzeniu.

## Plan integracji

### Etap 0 – zachowanie punktu odniesienia
- Nie zmieniać `main` RG40XXH-OS ani gałęzi NEXUS OS.
- Zapisać SHA bazowych commitów obu projektów.
- Utrzymywać listę komponentów wraz z plikiem źródłowym, licencją i docelowym miejscem.

### Etap 1 – sprzęt i boot
- Zweryfikować U-Boot/SPL, DRAM, partycje, DTB i oba warianty panelu.
- Porównać kernel config oraz wszystkie patche H700.
- Zbudować minimalny obraz bez podmiany warstwy aplikacyjnej.
- Zweryfikować boot, LCD, orientację/rozdzielczość, przyciski, baterię, ładowanie, ALSA i Wi-Fi/BT.

### Etap 2 – sterowniki i usługi
- Przenieść tylko potwierdzone sterowniki i reguły udev/init.
- Zmapować urządzenia input, DRM, ALSA, power_supply, UART/GPIO.
- RGB/MCU pozostawić jako nierozstrzygnięte do czasu odczytów z fizycznego urządzenia. Nie pisać do UART/GPIO i nie zmieniać napięć na podstawie samego DTS.

### Etap 3 – NEXUS userspace
- Zachować NEXUS launcher, Game Library i pozostałe funkcje jako warstwę nadrzędną.
- Dopasować backend uruchamiania gier i integrację RetroArch do działającego KMS/DRM/ALSA/input.
- Nie przenosić skryptów RG40XXH-OS, które zakładają jego partycję ROMS, nazwy usług lub układ rootfs, bez adaptacji.

### Kryteria zaliczenia
- Obraz kompiluje się powtarzalnie i ma sprawdzalne SHA256.
- Urządzenie uruchamia się z karty testowej bez naruszenia karty/systemu bazowego.
- Działa LCD (właściwy wariant panelu), D-pad/przyciski, dźwięk, odczyt baterii i ładowania, Wi-Fi oraz Bluetooth.
- Suspend/resume nie powoduje utraty obrazu ani wejścia.
- Każdy test sprzętowy jest opisany osobno od testów statycznych CI.

## Raport diagnostyczny urządzenia

Na uruchomionym systemie RG40XX H można wykonać bezpieczny, wyłącznie odczytowy raport:

```sh
sh scripts/collect-hardware-report.sh
```

Skrypt nie zmienia ustawień, nie zapisuje do urządzeń i nie odczytuje haseł ani konfiguracji sieci.
