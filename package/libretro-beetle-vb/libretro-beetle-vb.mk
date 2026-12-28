################################################################################
#
# libretro-beetle-vb - Virtual Boy
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_BEETLE_VB_VERSION = 3d8052cfee21bf3987545edc684c37f150155d4f
LIBRETRO_BEETLE_VB_SITE = $(call github,libretro,beetle-vb-libretro,$(LIBRETRO_BEETLE_VB_VERSION))
LIBRETRO_BEETLE_VB_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_BEETLE_VB_DEPENDENCIES = retroarch

define LIBRETRO_BEETLE_VB_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_BEETLE_VB_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mednafen_vb_libretro.so)
endef

$(eval $(generic-package))
