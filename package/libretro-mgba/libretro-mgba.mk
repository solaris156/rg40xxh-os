################################################################################
#
# libretro-mgba - Game Boy Advance
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_MGBA_VERSION = 0756cfb071bf1031b60777cfa02efa360a015c32
LIBRETRO_MGBA_SITE = $(call github,libretro,mgba,$(LIBRETRO_MGBA_VERSION))
LIBRETRO_MGBA_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_MGBA_DEPENDENCIES = retroarch

LIBRETRO_MGBA_SUPPORTS_IN_SOURCE_BUILD = NO
LIBRETRO_MGBA_CONF_OPTS = -DBUILD_LIBRETRO=ON -DBUILD_SDL=OFF -DBUILD_QT=OFF \
	-DBUILD_SHARED=OFF -DBUILD_STATIC=OFF -DSKIP_LIBRARY=ON \
	-DBUILD_GL=OFF -DBUILD_GLES2=OFF -DBUILD_GLES3=OFF -DUSE_DISCORD_RPC=OFF \
	-DUSE_FFMPEG=OFF -DUSE_MINIZIP=OFF -DUSE_LIBZIP=OFF -DUSE_SQLITE3=OFF \
	-DUSE_EDITLINE=OFF -DUSE_ELF=OFF -DUSE_LUA=OFF -DUSE_JSON_C=OFF
LIBRETRO_MGBA_CONF_ENV = $(LIBRETRO_CORE_MAKE_ENV)

define LIBRETRO_MGBA_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mgba_libretro.so)
endef

$(eval $(cmake-package))
