################################################################################
#
# libretro-genesis-plus-gx - Sega MD / MS / GG / SG-1000 / Mega CD
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_GENESIS_PLUS_GX_VERSION = 51348f65738b0c75f4b8b4488fbc67645e3769af
LIBRETRO_GENESIS_PLUS_GX_SITE = $(call github,libretro,Genesis-Plus-GX,$(LIBRETRO_GENESIS_PLUS_GX_VERSION))
LIBRETRO_GENESIS_PLUS_GX_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_GENESIS_PLUS_GX_DEPENDENCIES = retroarch

define LIBRETRO_GENESIS_PLUS_GX_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_GENESIS_PLUS_GX_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),genesis_plus_gx_libretro.so)
endef

$(eval $(generic-package))
