################################################################################
#
# libretro-mame2003-plus - Arcade (MAME 2003-Plus)
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_MAME2003_PLUS_VERSION = 51c91dd2c46cb7211832c9070bd9df6b74703f87
LIBRETRO_MAME2003_PLUS_SITE = $(call github,libretro,mame2003-plus-libretro,$(LIBRETRO_MAME2003_PLUS_VERSION))
LIBRETRO_MAME2003_PLUS_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_MAME2003_PLUS_DEPENDENCIES = retroarch

define LIBRETRO_MAME2003_PLUS_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_MAME2003_PLUS_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mame2003_plus_libretro.so)
endef

$(eval $(generic-package))
