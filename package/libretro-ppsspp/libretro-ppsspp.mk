################################################################################
#
# libretro-ppsspp - Sony PSP
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_PPSSPP_VERSION = v2.0.2
LIBRETRO_PPSSPP_SITE = https://github.com/hrydgard/ppsspp.git
LIBRETRO_PPSSPP_SITE_METHOD = git
LIBRETRO_PPSSPP_GIT_SUBMODULES = YES
LIBRETRO_PPSSPP_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_PPSSPP_DEPENDENCIES = retroarch

LIBRETRO_PPSSPP_SUPPORTS_IN_SOURCE_BUILD = NO
LIBRETRO_PPSSPP_DEPENDENCIES += libgles libegl
LIBRETRO_PPSSPP_CONF_OPTS = -DLIBRETRO=ON -DUSING_GLES2=ON -DUSING_EGL=OFF \
	-DUSING_X11_VULKAN=OFF -DVULKAN=OFF -DUSE_DISCORD=OFF -DUSE_MINIUPNPC=OFF \
	-DUSE_SYSTEM_FFMPEG=OFF -DUSE_FFMPEG=ON -DHEADLESS=OFF -DUNITTEST=OFF \
	-DUSE_WAYLAND_WSI=OFF -DUSING_FBDEV=OFF -DARM64=ON
LIBRETRO_PPSSPP_CONF_ENV = $(LIBRETRO_CORE_MAKE_ENV)

define LIBRETRO_PPSSPP_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),ppsspp_libretro.so)
endef

$(eval $(cmake-package))
