################################################################################
#
# libretro-snes9x - Super Nintendo
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_SNES9X_VERSION = af870e0e46e02c64818d02db221040cc06d4aafc
LIBRETRO_SNES9X_SITE = $(call github,libretro,snes9x,$(LIBRETRO_SNES9X_VERSION))
LIBRETRO_SNES9X_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_SNES9X_DEPENDENCIES = retroarch

define LIBRETRO_SNES9X_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/libretro -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_SNES9X_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),snes9x_libretro.so)
endef

$(eval $(generic-package))
