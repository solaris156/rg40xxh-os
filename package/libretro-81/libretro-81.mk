################################################################################
#
# libretro-81 - Sinclair ZX81
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_81_VERSION = 23d3c04f6b0ad608a70a6a958aa2164952a35444
LIBRETRO_81_SITE = $(call github,libretro,81-libretro,$(LIBRETRO_81_VERSION))
LIBRETRO_81_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_81_DEPENDENCIES = retroarch

define LIBRETRO_81_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_81_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),81_libretro.so)
endef

$(eval $(generic-package))
