################################################################################
#
# libretro-gpsp - Game Boy Advance (dynarec)
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_GPSP_VERSION = 6d362f608b1ea758062c8a0720f921946229ecf6
LIBRETRO_GPSP_SITE = $(call github,libretro,gpsp,$(LIBRETRO_GPSP_VERSION))
LIBRETRO_GPSP_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_GPSP_DEPENDENCIES = retroarch

define LIBRETRO_GPSP_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=arm64
endef

define LIBRETRO_GPSP_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),gpsp_libretro.so)
endef

$(eval $(generic-package))
