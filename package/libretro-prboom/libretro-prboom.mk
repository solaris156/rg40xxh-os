################################################################################
#
# libretro-prboom - Doom (PrBoom)
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_PRBOOM_VERSION = f9da7afd6407b762b655f22b3745246420df26d9
LIBRETRO_PRBOOM_SITE = $(call github,libretro,libretro-prboom,$(LIBRETRO_PRBOOM_VERSION))
LIBRETRO_PRBOOM_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_PRBOOM_DEPENDENCIES = retroarch

define LIBRETRO_PRBOOM_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_PRBOOM_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),prboom_libretro.so)
endef

$(eval $(generic-package))
