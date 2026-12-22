################################################################################
#
# libretro-atari800 - Atari 5200 / 800 / XL / XE
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_ATARI800_VERSION = 4bbc6e4f9e78b10efded89515669251945366406
LIBRETRO_ATARI800_SITE = $(call github,libretro,libretro-atari800,$(LIBRETRO_ATARI800_VERSION))
LIBRETRO_ATARI800_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_ATARI800_DEPENDENCIES = retroarch

define LIBRETRO_ATARI800_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_ATARI800_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),atari800_libretro.so)
endef

$(eval $(generic-package))
