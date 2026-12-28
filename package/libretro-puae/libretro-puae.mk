################################################################################
#
# libretro-puae - Commodore Amiga
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_PUAE_VERSION = cf9ae8b26fdb9a8c81f49cb4cc2345df9e758c53
LIBRETRO_PUAE_SITE = $(call github,libretro,libretro-uae,$(LIBRETRO_PUAE_VERSION))
LIBRETRO_PUAE_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_PUAE_DEPENDENCIES = retroarch

define LIBRETRO_PUAE_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_PUAE_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),puae_libretro.so)
endef

$(eval $(generic-package))
