################################################################################
#
# libretro-opera - 3DO
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_OPERA_VERSION = ad9d717a44076282f059830ddf52f716bbd844d2
LIBRETRO_OPERA_SITE = $(call github,libretro,opera-libretro,$(LIBRETRO_OPERA_VERSION))
LIBRETRO_OPERA_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_OPERA_DEPENDENCIES = retroarch

define LIBRETRO_OPERA_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_OPERA_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),opera_libretro.so)
endef

$(eval $(generic-package))
