################################################################################
#
# libretro-pokemini - Pokemon Mini
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_POKEMINI_VERSION = 132111b76343559860532a1ccc094f93f1ed5650
LIBRETRO_POKEMINI_SITE = $(call github,libretro,PokeMini,$(LIBRETRO_POKEMINI_VERSION))
LIBRETRO_POKEMINI_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_POKEMINI_DEPENDENCIES = retroarch

define LIBRETRO_POKEMINI_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_POKEMINI_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),pokemini_libretro.so)
endef

$(eval $(generic-package))
