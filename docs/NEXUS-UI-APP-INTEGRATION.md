# NEXUS UI and hardware detection integration on RG40XXH-OS

Target branch: `integration/nexus-os-hardware-base`

The repositories `nexus-os` and `rg40xxh-os` remain separate. This branch is an integration and validation workspace. Existing RG40XXH-OS boot flow and EmulationStation frontend remain the fallback.

## Approved phase

Included now:
1. NEXUS Launcher, adapted as an optional SDL2/KMS frontend.
2. NEXUS interface layer represented by the launcher screens, controller navigation and shared runtime configuration.
3. NEXUS Themes package with selectable palettes and persistent user override.
4. Read-only hardware inventory and driver diagnostics.

Deferred:
- NEXUS App Manager and its package-repository backend.
- Emulator Manager.
- Save Manager and all save-state/save-game path changes.

## Launcher and interface

The existing `package/nexus-launcher` is an adapted C++17 SDL2/SDL2_ttf application. It scans configured ROM folders, supports controller navigation and launches the configured emulator. It remains optional and must not silently replace the existing frontend.

Runtime theme loading now checks `/userdata/system/theme.conf` first and falls back to `/etc/nexus/theme.conf`. The user override is stored on the writable user-data partition.

## Themes

Optional Buildroot package: `BR2_PACKAGE_NEXUS_THEMES`.

Installed commands:
- `nexus-launcher-toggle enable|disable|status` — explicitly enable or disable launcher autostart. It is disabled by default so the existing frontend remains available.
- `nexus-theme list` — list installed palettes.
- `nexus-theme current` — show the active configuration.
- `nexus-theme apply midnight|amber|classic` — apply a theme and restart the launcher if its supervisor is active.
- `nexus-theme reset` — remove the user override and return to the default palette.

Theme files use a constrained RGB schema. The command validates keys, duplicate entries and channel ranges before replacing the user configuration. It does not modify the read-only second SD card.

## Hardware detection and driver diagnostics

Optional Buildroot package: `BR2_PACKAGE_NEXUS_HWDETECT`.

Installed command: `nexus-hwdetect`.

It reports:
- Device Tree model and compatible strings.
- Kernel version and architecture.
- DRM devices and backlight nodes.
- Power-supply devices.
- Devices on platform, I2C, SPI, USB and MMC buses.
- Active driver symlinks and modalias values where exposed by sysfs.
- Conservative subsystem hints for devices without a bound driver.

This is intentionally read-only. It does not call modprobe, write to sysfs, install firmware or replace kernel drivers. On embedded Buildroot systems many drivers are built into the kernel and are not installable as separate packages. Any future automatic driver selection must be based on the exact modalias, kernel configuration, Device Tree and hardware revision. Unknown devices must be reported for review rather than guessed.

## Compatibility and safety rules

- All changes stay on this integration branch. Do not modify either repository's main branch.
- NEXUS packages are optional Buildroot components.
- NEXUS Launcher autostart is not enabled by this phase; keep the existing frontend as fallback until physical tests pass.
- Do not change kernel, DTB, GPIO, UART, power, bootloader or save-data behavior as part of this UI phase.
- Do not write to the second SD card.
- Do not claim hardware validation from a successful compile or static check.
- Do not automatically load or install a driver based only on a generic device name.

## Validation gates

1. Build the new optional packages with the RG40XXH-OS Buildroot/toolchain.
2. Verify theme commands and invalid-theme rejection.
3. Verify hardware report is read-only and does not attempt module loading or sysfs writes.
4. Boot a test image on the physical RG40XX H and check LCD revision, controller input, display release/restore, game launch and return-to-menu.
5. Compare the hardware report against the exact device revision before considering any driver or firmware change.

A successful CI build proves package integration only. It does not prove that the image boots or that a detected device works correctly.
