################################################################################
#
# libretro-vice - Commodore 64
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_VICE_VERSION = cd72607de795d70fee50b77b8ada053c7847ef55
LIBRETRO_VICE_SITE = $(call github,libretro,vice-libretro,$(LIBRETRO_VICE_VERSION))
LIBRETRO_VICE_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_VICE_DEPENDENCIES = retroarch

define LIBRETRO_VICE_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix EMUTYPE=x64
endef

define LIBRETRO_VICE_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),vice_x64_libretro.so)
endef

$(eval $(generic-package))
