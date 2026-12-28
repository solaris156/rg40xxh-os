# Aktualizacje OTA w RG40XXH-OS

Mechanizm wzorowany jest na systemie aktualizacji dArkOS (skrypt pobierający
z GitHuba po wcześniejszym teście łączności i kończący się kodem 187).

## Po stronie urządzenia

Polecenie `rg40xxh-update` (pakiet `rg40xxh-system`):

1. Pobiera `$OTA_URL/LICENSE` – test łączności (jak w dArkOS).
2. Pobiera `$OTA_URL/latest.txt`:
   ```
   VERSION=20261222
   FILE=rg40xxh-os-update-20261222.tar.xz
   SHA256=<sha256 pliku FILE>
   MIN_VERSION=20260101   # opcjonalnie
   ```
3. Porównuje `VERSION` z `RG40XXH_OS_VERSION` z `/etc/rg40xxh-release`.
4. Pobiera paczkę do `/userdata/system/update/` (z wznawianiem) i sprawdza sumę SHA256.
5. Rozpakowuje paczkę:
   - `rootfs/` – nakładane na `/` (`tar --unlink-first`),
   - `boot/` – kopiowane na partycję BOOT (poprzednie `Image`/`*.dtb` trafiają do `/boot/backup/`),
   - `removed.txt` – lista plików do usunięcia (opcjonalnie),
   - `update.sh` – skrypt migracji uruchamiany na końcu (opcjonalnie).
6. Odświeża PortMastera i kończy się kodem **187** (sukces – wymagany restart).

Tryb `rg40xxh-update check` tylko sprawdza dostępność nowej wersji.
Log: `ROMS/system/logs/update.log`.

Adres serwera ustawia `OTA_URL` w `/etc/rg40xxh.conf` (można nadpisać w
`ROMS/system/rg40xxh.conf`).

## Po stronie budowania

`post-image.sh` wywołuje `scripts/mkota.sh`, który tworzy w
`output/images/ota/` paczkę `rg40xxh-os-update-<wersja>.tar.xz` oraz
`latest.txt`. Wersję ustawia zmienna środowiskowa przy budowaniu:

```
RG40XXH_OS_VERSION=20261222 make
```

Zawartość `output/images/ota/` oraz plik `LICENSE` publikuje się pod adresem
`OTA_URL` (np. repozytorium GitHub z gałęzią `main`).

## Ograniczenia

- Aktualizacja nakłada pliki na działający system – zmiana bibliotek
  używanych przez ES-DE zaczyna działać po restarcie (dlatego kod 187 = restart).
- Bootloader (U-Boot) nie jest aktualizowany przez OTA; w razie potrzeby
  należy wgrać pełny obraz.
- Przed pierwszym wydaniem trzeba zmienić `OTA_URL` na własny serwer.
