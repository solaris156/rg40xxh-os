################################################################################
#
# libretro-prosystem - Atari 7800
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_PROSYSTEM_VERSION = 8a88014287c7a01cd568067e5a557d0a2b2a051f
LIBRETRO_PROSYSTEM_SITE = $(call github,libretro,prosystem-libretro,$(LIBRETRO_PROSYSTEM_VERSION))
LIBRETRO_PROSYSTEM_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_PROSYSTEM_DEPENDENCIES = retroarch

define LIBRETRO_PROSYSTEM_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_PROSYSTEM_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),prosystem_libretro.so)
endef

$(eval $(generic-package))
