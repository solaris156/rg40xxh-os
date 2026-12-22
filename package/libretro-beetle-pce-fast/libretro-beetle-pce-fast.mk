################################################################################
#
# libretro-beetle-pce-fast - PC Engine / TurboGrafx-16 / PCE-CD
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_BEETLE_PCE_FAST_VERSION = 2e08e70fdb558ad865b738d48ffab5b03c4716e7
LIBRETRO_BEETLE_PCE_FAST_SITE = $(call github,libretro,beetle-pce-fast-libretro,$(LIBRETRO_BEETLE_PCE_FAST_VERSION))
LIBRETRO_BEETLE_PCE_FAST_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_BEETLE_PCE_FAST_DEPENDENCIES = retroarch

define LIBRETRO_BEETLE_PCE_FAST_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_BEETLE_PCE_FAST_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mednafen_pce_fast_libretro.so)
endef

$(eval $(generic-package))
