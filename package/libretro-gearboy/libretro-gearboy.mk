################################################################################
#
# libretro-gearboy - Game Boy / Game Boy Color
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_GEARBOY_VERSION = c609e3382a3b39560c53d7454d47b8e66b7c5ebf
LIBRETRO_GEARBOY_SITE = $(call github,drhelius,Gearboy,$(LIBRETRO_GEARBOY_VERSION))
LIBRETRO_GEARBOY_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_GEARBOY_DEPENDENCIES = retroarch

define LIBRETRO_GEARBOY_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/platforms/libretro -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_GEARBOY_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),gearboy_libretro.so)
endef

$(eval $(generic-package))
