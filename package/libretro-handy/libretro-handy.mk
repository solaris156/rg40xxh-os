################################################################################
#
# libretro-handy - Atari Lynx
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_HANDY_VERSION = bc55d462f0b2d6b073ea93dc552ebd73cec60fd1
LIBRETRO_HANDY_SITE = $(call github,libretro,libretro-handy,$(LIBRETRO_HANDY_VERSION))
LIBRETRO_HANDY_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_HANDY_DEPENDENCIES = retroarch

define LIBRETRO_HANDY_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_HANDY_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),handy_libretro.so)
endef

$(eval $(generic-package))
