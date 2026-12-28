################################################################################
#
# emulationstation-de
#
################################################################################

EMULATIONSTATION_DE_VERSION = 3.5.0
EMULATIONSTATION_DE_SOURCE = emulationstation-de-v$(EMULATIONSTATION_DE_VERSION).tar.gz
EMULATIONSTATION_DE_SITE = https://gitlab.com/es-de/emulationstation-de/-/archive/v$(EMULATIONSTATION_DE_VERSION)
EMULATIONSTATION_DE_LICENSE = MIT
EMULATIONSTATION_DE_LICENSE_FILES = LICENSE
EMULATIONSTATION_DE_SUPPORTS_IN_SOURCE_BUILD = NO

EMULATIONSTATION_DE_DEPENDENCIES = host-pkgconf host-gettext-gnu \
	sdl2 ffmpeg freeimage freetype harfbuzz icu libcurl libgit2 pugixml \
	alsa-lib bluez5_utils poppler libgles libegl

# GL=OFF/GLES=ON         - Mali-G31 + Panfrost (OpenGL ES 3.1)
# APPLICATION_UPDATER=OFF - aktualizacje dostarcza nasz system OTA
# DEINIT_ON_LAUNCH=ON     - wymagane przy pracy bezpośrednio na KMS/DRM
# COMPILE_LOCALIZATIONS   - katalogi .mo (m.in. polski) kompiluje msgfmt hosta
EMULATIONSTATION_DE_CONF_OPTS = \
	-DGL=OFF \
	-DGLES=ON \
	-DAPPLICATION_UPDATER=OFF \
	-DDEINIT_ON_LAUNCH=ON \
	-DVIDEO_HW_DECODING=OFF \
	-DCOMPILE_LOCALIZATIONS=ON \
	-DMSGFMT_BINARY=$(HOST_DIR)/bin/msgfmt \
	-DCMAKE_BUILD_TYPE=Release

# Usuwamy pliki zbędne na urządzeniu bez pulpitu (ikony, .desktop, man)
define EMULATIONSTATION_DE_REMOVE_DESKTOP_FILES
	rm -rf $(TARGET_DIR)/usr/share/applications/org.es_de.frontend.desktop \
		$(TARGET_DIR)/usr/share/pixmaps/org.es_de.frontend.svg \
		$(TARGET_DIR)/usr/share/icons/hicolor/scalable/apps/org.es_de.frontend.svg \
		$(TARGET_DIR)/usr/share/metainfo/org.es_de.frontend.appdata.xml \
		$(TARGET_DIR)/usr/share/man/man6/es-de.6.gz
endef
EMULATIONSTATION_DE_POST_INSTALL_TARGET_HOOKS += EMULATIONSTATION_DE_REMOVE_DESKTOP_FILES
# ldd hosta nie czyta bibliotek ARM64 (kompilacja skrośna)
define EMULATIONSTATION_DE_FIX_POPPLER
    $(SED) '/GET_PREREQUISITES(/d' $(@D)/CMake/Packages/FindPoppler.cmake
endef
EMULATIONSTATION_DE_POST_PATCH_HOOKS += EMULATIONSTATION_DE_FIX_POPPLER
$(eval $(cmake-package))
