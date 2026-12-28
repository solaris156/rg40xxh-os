################################################################################
#
# libretro-o2em - Magnavox Odyssey2 / Videopac
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_O2EM_VERSION = 14629e951febf3ff15d3ecb47cc8b4d010e8f535
LIBRETRO_O2EM_SITE = $(call github,libretro,libretro-o2em,$(LIBRETRO_O2EM_VERSION))
LIBRETRO_O2EM_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_O2EM_DEPENDENCIES = retroarch

define LIBRETRO_O2EM_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_O2EM_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),o2em_libretro.so)
endef

$(eval $(generic-package))
