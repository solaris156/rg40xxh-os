################################################################################
#
# libretro-gambatte - Game Boy / Game Boy Color
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_GAMBATTE_VERSION = c0d68b5558324305da54bd5d1a31af66c4b0bf5a
LIBRETRO_GAMBATTE_SITE = $(call github,libretro,gambatte-libretro,$(LIBRETRO_GAMBATTE_VERSION))
LIBRETRO_GAMBATTE_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_GAMBATTE_DEPENDENCIES = retroarch

define LIBRETRO_GAMBATTE_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_GAMBATTE_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),gambatte_libretro.so)
endef

$(eval $(generic-package))
