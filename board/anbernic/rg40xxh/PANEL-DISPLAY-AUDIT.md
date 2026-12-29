# Audyt wyświetlacza — Anbernic RG40XX H

Stan na 2026-12-29. Dokument dotyczy wyłącznie RG40XX H / Allwinner H700.

## Dane potwierdzone na urządzeniu Stock OS Mod

- Aktywna rozdzielczość: 640 × 480.
- Interfejs obrazu: równoległy RGB24 przez LCD0/TCON.
- Panel sterowany dodatkowo po 3-wire SPI.
- Piny magistrali SPI w bazowym DTS: PI9 (SCK), PI10 (MOSI), PI8 (CS).
- Reset panelu: PI14.
- Zasilanie panelu: 3,3 V sterowane przez PI15.
- Podświetlenie: PWM0 na PD28.
- PWM z debugfs: okres 20 000 ns (50 kHz), polaryzacja inverse, zmierzone wypełnienie 5 547 ns.
- Pinctrl potwierdza PD0–PD27 jako LCD0 oraz PD28 jako PWM0.

### Timingi z Device Tree Stock OS Mod

- Pixel clock: 24 MHz.
- H: active 640, front porch 64, sync 20, back porch 46; total 770.
- V: active 480, front porch 23, sync 4, back porch 15; total 522.
- Wyliczone odświeżanie: około 59,75 Hz.

To są wartości odczytane z DT Stock OS Mod. Nie należy ich mylić z timingami, które zwracał fbdev ioctl dla innego trybu.

## Implementacja w RG40XXH-OS

Łańcuch obsługi panelu jest już przygotowany w patchach:

- `0010-rg35xx-enable-HDMI-LCD.patch` dodaje RGB/TCON, 3-wire SPI, reset PI14, regulator panelu PI15 i połączenie backlight.
- `0015-...generic_mipi_panel_driver.patch` dodaje sterownik `DRM_PANEL_MIPI`.
- `0016-rg35xx-2024-use-panel-mipi-dpi-spi-driver.patch` ustawia kompatybilność panelu z `panel-mipi-dpi-spi`.
- DTS RG40XX H wybiera `anbernic,rg40xx-panel`; wariant V2 wybiera `anbernic,rg40xx-v2-panel`.
- `CONFIG_DRM_PANEL_MIPI=y` jest w konfiguracji kernela.

Sterownik generyczny wymaga jednak pliku firmware. Podczas probe wywołuje `request_firmware()` dla:

- `/lib/firmware/panels/anbernic,rg40xx-panel.panel`
- `/lib/firmware/panels/anbernic,rg40xx-v2-panel.panel`

W aktualnym repozytorium nie ma tych plików ani kroku, który instaluje je do rootfs. Samo skompilowanie sterownika nie wystarczy: bez odpowiedniego pliku firmware probe panelu zakończy się błędem. To obecnie główna nierozwiązana zależność uruchomienia LCD.

## Weryfikacja sekwencji inicjalizacji

Analiza stockowego U-Boota opublikowana w repozytorium Handtop porównuje sekwencje inicjalizacji RG40XX H z plikami ROCKNIX:

- PE6 high / `lcd_type=0`: najbliższy `rg40xx-panel`, podobieństwo sekwencji 0,97.
- PE6 low / `lcd_type=1`: najbliższy `rg40xx-v2-panel`, podobieństwo 0,99.
- Stockowy U-Boot RG40XX H odczytuje PE6 bez wcześniejszego włączania pull-up.

Źródło: https://github.com/Handtop/handtop/blob/main/ports/evidence/stock-firmware.md

To mocny dowód zgodności sekwencji komend, ale nie jest pomiarem PE6 na konkretnym egzemplarzu ani testem działania panelu pod Linuxem. Nazwa `fog_fj035fhd05_v1` sama w sobie nie rozstrzyga, który wariant panelu jest zamontowany.

## Ważna różnica timingów firmware ROCKNIX

Pliki ROCKNIX dla obu wariantów zawierają tryb 640 × 480 z zegarem 27 MHz i timingami H: 64/4/42 oraz V: 100/4/16. To różni się od timingów 24 MHz i 770 × 522 odczytanych z DT Stock OS Mod.

Pliki znalezione w ROCKNIX:

- V1: `anbernic,rg40xx-panel.panel`, SHA blob: `616ce19955ee5568a1b72e16251ab686eb5959d4`.
- V2: `anbernic,rg40xx-v2-panel.panel`, SHA blob: `81a02e55ce2a90eb2aac53938bd61f7e09f32804`.

Nie kopiujemy ich automatycznie do repozytorium: nie znaleziono jednoznacznej, osobnej licencji tych plików (repozytorium ROCKNIX zwraca `NOASSERTION`). Zgodność sekwencji nie rozwiązuje kwestii prawa do redystrybucji. Przed dodaniem binariów trzeba potwierdzić licencję albo uzyskać zgodę autora. Nie należy też podmieniać timingów bez testu na urządzeniu.

## Zmiana PWM w tej gałęzi

Patch `0013` został skorygowany na podstawie pomiaru:

- PWM0, kanał 0, PD28.
- Okres 20 000 ns = 50 kHz.
- Polaryzacja inverse.
- Zakres jasności 0–100 i domyślny poziom 50.

Domyślny poziom 50 jest punktem startowym opartym na `lcd_backlight=50` w stockowym DT. Krzywą jasności i rzeczywisty poziom podświetlenia trzeba potwierdzić po uruchomieniu obrazu.

## Następne warunki przed uznaniem LCD za działający

1. Ustalić odczyt PE6 na konkretnym RG40XX H i wybrać właściwy wariant panelu.
2. Uzyskać legalne źródło pliku firmware dla wybranego wariantu.
3. Zainstalować firmware do `/lib/firmware/panels/` i sprawdzić, czy panel driver przechodzi probe.
4. Potwierdzić obraz, odświeżanie, reset, zasilanie i regulację podświetlenia na fizycznym urządzeniu.

Do czasu wykonania tych testów nie oznaczać obsługi LCD jako zakończonej.


## Dodatkowa analiza binarnego kernela Stock OS (2026-12-30)

Na podstawie dostarczonego disassembly obrazu kernela ARM64:

- Funkcja pod adresem runtime `0xffffff8008d5fdb4` otrzymuje wskaźnik tekstowy w `x0`.
- Dla niepustego tekstu porównuje 3 bajty z literałem pod adresem `0xffffff8008c36a5f` (wywołanie funkcji porównującej pod `0xffffff80083a9820`).
- Gdy porównanie jest równe, zapisuje wartość `1` do globalnej zmiennej pod `0xffffff80091bcce0`; w przeciwnym przypadku zapisuje `0`.
- Następnie odczytuje tę zmienną i loguje ją przez format `allen_boe_lcd=%d, str=%s`.
- Funkcja eksportowana `allen_get_lcd_type` jedynie odczytuje tę globalną zmienną. Nie wykonuje odczytu GPIO.
- `LCD_panel_init` odczytuje tę samą zmienną i wybiera jedną z dwóch ścieżek inicjalizacji zależnie od tego, czy wartość wynosi 1.

### Co z tego wynika, a czego jeszcze nie dowiedziono

To potwierdza, że stockowy kernel ma tekstowy mechanizm ustawiania wewnętrznego `lcd_type` na 0 albo 1. Sama funkcja ustawiająca wartość nie odczytuje PE6. Nie mamy jeszcze pełnego dowodu, że literał porównywany przez tę funkcję jest dokładnie wartością `boe` ani że ta funkcja jest zarejestrowana bezpośrednio pod parametrem `lcd_type=`; wymaga to prześledzenia rejestracji callbacku i bajtów literału.

Na urządzeniu w `/proc/cmdline` występuje `lcd_type=boe`, a wcześniejszy log stockowego sterownika panelu raportował `lcd_type=1`. Są to zgodne obserwacje, ale bez potwierdzenia ścieżki rejestracji nie należy traktować ich jako dowodu, że tekst z cmdline jest jedynym źródłem wartości globalnej.

Zewnętrzna analiza stockowego U-Boota RG40XX H w repozytorium Handtop wiąże PE6 low / wewnętrzne `lcd_type=1` z sekwencją panelu V2, a PE6 high / `lcd_type=0` z V1. To uzasadnia traktowanie V2 jako ważnego wariantu testowego, ale nie wystarcza do automatycznej zmiany DTS ani do stwierdzenia, że każdy egzemplarz RG40XX H ma V2.

**Decyzja dla RG40XXH-OS:** na tym etapie nie zmieniamy na ślepo domyślnego wariantu DTS. Najpierw należy potwierdzić powiązanie tekstowego parametru z callbackiem oraz dostępność legalnego firmware dla wybranego wariantu. Nie dodajemy binariów ROCKNIX o nieustalonej licencji.
