################################################################################
#
# libretro-stella2014 - Atari 2600
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_STELLA2014_VERSION = 7d1361e407e63f29e52892655069e5fb4096e691
LIBRETRO_STELLA2014_SITE = $(call github,libretro,stella2014-libretro,$(LIBRETRO_STELLA2014_VERSION))
LIBRETRO_STELLA2014_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_STELLA2014_DEPENDENCIES = retroarch

define LIBRETRO_STELLA2014_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_STELLA2014_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),stella2014_libretro.so)
endef

$(eval $(generic-package))
