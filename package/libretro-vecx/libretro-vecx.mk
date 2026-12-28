################################################################################
#
# libretro-vecx - Vectrex
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_VECX_VERSION = dccff5402a16d1ea7c112095a8e42632bf149506
LIBRETRO_VECX_SITE = $(call github,libretro,libretro-vecx,$(LIBRETRO_VECX_VERSION))
LIBRETRO_VECX_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_VECX_DEPENDENCIES = retroarch

define LIBRETRO_VECX_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix HAS_GPU=0
endef

define LIBRETRO_VECX_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),vecx_libretro.so)
endef

$(eval $(generic-package))
