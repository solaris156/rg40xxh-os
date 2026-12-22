################################################################################
#
# libretro-flycast - Sega Dreamcast / NAOMI / Atomiswave
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_FLYCAST_VERSION = v2.7
LIBRETRO_FLYCAST_SITE = https://github.com/flyinghead/flycast.git
LIBRETRO_FLYCAST_SITE_METHOD = git
LIBRETRO_FLYCAST_GIT_SUBMODULES = YES
LIBRETRO_FLYCAST_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_FLYCAST_DEPENDENCIES = retroarch

LIBRETRO_FLYCAST_SUPPORTS_IN_SOURCE_BUILD = NO
LIBRETRO_FLYCAST_DEPENDENCIES += libgles
LIBRETRO_FLYCAST_CONF_OPTS = -DLIBRETRO=ON -DUSE_GLES=ON -DUSE_VULKAN=OFF \
	-DUSE_OPENMP=OFF -DWITH_SYSTEM_ZLIB=ON -DUSE_HOST_LIBZIP=OFF
LIBRETRO_FLYCAST_DEPENDENCIES += zlib
LIBRETRO_FLYCAST_CONF_ENV = $(LIBRETRO_CORE_MAKE_ENV)

define LIBRETRO_FLYCAST_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),flycast_libretro.so)
endef

$(eval $(cmake-package))
