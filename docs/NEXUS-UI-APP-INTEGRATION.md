# NEXUS UI and application integration on RG40XXH-OS

Target branch: `integration/nexus-os-hardware-base`

This work keeps `nexus-os` and `rg40xxh-os` as separate repositories. NEXUS components are integrated as optional Buildroot packages; the RG40XXH-OS default frontend and boot flow are not replaced until the NEXUS launcher has passed build and device validation.

## Scope approved for this integration

1. NEXUS Launcher: port and adapt the SDL2/KMS launcher to the RG40XXH-OS Buildroot tree and runtime paths.
2. NEXUS Themes and interface: introduce a shared theme/configuration layer for launcher screens. The current NEXUS source tree has a native launcher but no standalone theme package, so this is a new compatibility layer rather than a direct package copy.
3. NEXUS App Manager: port the SDL2 UI and CLI scripts only after auditing the package-repository backend and persistent-data assumptions. The manager must not overwrite system files or install unverified packages.
4. Emulator Manager: create a separate manager for emulator/core availability, system-to-emulator mapping, BIOS status and per-system settings. The current NEXUS tree has emulator packages and launcher mappings, but no standalone emulator-manager application to copy.
5. Save Manager: explicitly deferred. Do not modify save-state or save-game paths, policies, or existing frontend behavior in this phase.

## Initial compatibility findings

- NEXUS Launcher is a C++17 SDL2/SDL2_ttf application targeting 640x480 KMS/DRM. It reads `/etc/nexus/systems.conf`, scans `/userdata/roms` and optionally `/mnt/nexus-sd2`, and starts RetroArch or PPSSPP.
- Its startup script assumes `/userdata`, `/dev/dri/card0`, Polish locale and NEXUS helper commands. These assumptions must be reconciled with RG40XXH-OS before enabling autostart.
- NEXUS App Manager UI depends on Python 3, SDL2, SDL2_ttf, `nexus-apps` and `nexus-ports`. The latter two scripts have their own repository, archive-validation, persistent-storage and PortMaster assumptions. Copying only the UI would produce a non-functional manager.
- RG40XXH-OS already builds EmulationStation Desktop Edition and RetroArch. NEXUS Launcher must therefore be selectable as an alternative frontend, not silently replace the existing frontend.
- Both trees use SDL2/KMSDRM and Python 3 in their current configurations, but exact package options and toolchain compatibility still need build-time verification.
- The NEXUS source tree does not currently contain a standalone theme package or emulator-manager application. These need to be designed against the RG40XXH-OS runtime rather than treated as existing components.

## Integration rules

- Keep all changes on this integration branch; do not modify either repository's main branch.
- Add Buildroot packages as optional components with explicit Kconfig switches.
- Do not enable NEXUS autostart by default until the image boots and controller input, display release/restore, game launch and return-to-menu have been tested on the physical RG40XX H.
- Keep the existing EmulationStation frontend available as a fallback.
- Do not change kernel, DTB, GPIO, UART, power, bootloader or save-data behavior as part of the UI port.
- Do not claim hardware validation from a successful compile or static test.

## Planned implementation order

1. Port Launcher package and configuration as an opt-in frontend; reconcile paths and helper commands.
2. Add shared theme schema, default theme assets/configuration and runtime theme selection.
3. Port App Manager together with its required CLI/backend dependencies, after checking repository trust and package installation boundaries.
4. Implement Emulator Manager around the emulator/core packages already available in RG40XXH-OS; initially support read-only inventory and configuration editing with validation.
5. Add CI build and static checks. Hardware validation remains a separate required gate.

## Acceptance criteria

- Existing RG40XXH-OS default boot/frontend remains unchanged when NEXUS options are disabled.
- NEXUS components build using the target tree's Buildroot/toolchain without importing NEXUS kernel or bootloader settings.
- Launcher and manager do not write to the second SD card when it is mounted read-only.
- Package installation validates HTTPS, archive paths and checksums and writes only to the persistent application area.
- Emulator mapping changes are validated and reversible.
- Save Manager remains out of scope until separately approved.
