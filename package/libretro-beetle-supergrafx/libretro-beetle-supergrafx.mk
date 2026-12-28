################################################################################
#
# libretro-beetle-supergrafx - PC Engine SuperGrafx
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_BEETLE_SUPERGRAFX_VERSION = 9c11dcd213a79d57d2c86313971631af801f2cdc
LIBRETRO_BEETLE_SUPERGRAFX_SITE = $(call github,libretro,beetle-supergrafx-libretro,$(LIBRETRO_BEETLE_SUPERGRAFX_VERSION))
LIBRETRO_BEETLE_SUPERGRAFX_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_BEETLE_SUPERGRAFX_DEPENDENCIES = retroarch

define LIBRETRO_BEETLE_SUPERGRAFX_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_BEETLE_SUPERGRAFX_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mednafen_supergrafx_libretro.so)
endef

$(eval $(generic-package))
