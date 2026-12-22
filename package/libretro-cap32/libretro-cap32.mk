################################################################################
#
# libretro-cap32 - Amstrad CPC
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_CAP32_VERSION = 53ad3c3757fb8a7db1e77188248414be21ae20a0
LIBRETRO_CAP32_SITE = $(call github,libretro,libretro-cap32,$(LIBRETRO_CAP32_VERSION))
LIBRETRO_CAP32_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_CAP32_DEPENDENCIES = retroarch

define LIBRETRO_CAP32_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_CAP32_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),cap32_libretro.so)
endef

$(eval $(generic-package))
