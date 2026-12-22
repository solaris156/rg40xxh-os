################################################################################
#
# libretro-quicknes - Nintendo NES (szybki)
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_QUICKNES_VERSION = 26bb785c9deddb66a17717b21bb4e328f03ade32
LIBRETRO_QUICKNES_SITE = $(call github,libretro,QuickNES_Core,$(LIBRETRO_QUICKNES_VERSION))
LIBRETRO_QUICKNES_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_QUICKNES_DEPENDENCIES = retroarch

define LIBRETRO_QUICKNES_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_QUICKNES_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),quicknes_libretro.so)
endef

$(eval $(generic-package))
