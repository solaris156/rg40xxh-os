################################################################################
#
# libretro-snes9x2010 - Super Nintendo (lekki)
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_SNES9X2010_VERSION = 7ed573616f6d2048634d9408d73b201fe51c0cb7
LIBRETRO_SNES9X2010_SITE = $(call github,libretro,snes9x2010,$(LIBRETRO_SNES9X2010_VERSION))
LIBRETRO_SNES9X2010_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_SNES9X2010_DEPENDENCIES = retroarch

define LIBRETRO_SNES9X2010_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_SNES9X2010_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),snes9x2010_libretro.so)
endef

$(eval $(generic-package))
