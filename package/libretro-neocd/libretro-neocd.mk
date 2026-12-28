################################################################################
#
# libretro-neocd - Neo Geo CD
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_NEOCD_VERSION = b1e04c738cb48a1dae0574b8877f6a116d270ca1
LIBRETRO_NEOCD_SITE = $(call github,libretro,neocd_libretro,$(LIBRETRO_NEOCD_VERSION))
LIBRETRO_NEOCD_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_NEOCD_DEPENDENCIES = retroarch

define LIBRETRO_NEOCD_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_NEOCD_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),neocd_libretro.so)
endef

$(eval $(generic-package))
