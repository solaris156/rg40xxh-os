################################################################################
#
# libretro-fceumm - Nintendo NES / Famicom
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_FCEUMM_VERSION = fb919fb6fa881aaa6279b765d480220579e5c606
LIBRETRO_FCEUMM_SITE = $(call github,libretro,libretro-fceumm,$(LIBRETRO_FCEUMM_VERSION))
LIBRETRO_FCEUMM_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_FCEUMM_DEPENDENCIES = retroarch

define LIBRETRO_FCEUMM_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_FCEUMM_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),fceumm_libretro.so)
endef

$(eval $(generic-package))
