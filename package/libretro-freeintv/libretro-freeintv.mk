################################################################################
#
# libretro-freeintv - Mattel Intellivision
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_FREEINTV_VERSION = 73d7dc863e0cadc798c0cdf110901dd0a0ed8c36
LIBRETRO_FREEINTV_SITE = $(call github,libretro,FreeIntv,$(LIBRETRO_FREEINTV_VERSION))
LIBRETRO_FREEINTV_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_FREEINTV_DEPENDENCIES = retroarch

define LIBRETRO_FREEINTV_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_FREEINTV_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),freeintv_libretro.so)
endef

$(eval $(generic-package))
