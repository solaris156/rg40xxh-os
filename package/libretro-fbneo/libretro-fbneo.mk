################################################################################
#
# libretro-fbneo - Arcade (FinalBurn Neo), Neo Geo, CPS1/2/3
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_FBNEO_VERSION = 88e7f4a5966d1f5f6e9a6ea889c406dce7b3d4ab
LIBRETRO_FBNEO_SITE = $(call github,libretro,FBNeo,$(LIBRETRO_FBNEO_VERSION))
LIBRETRO_FBNEO_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_FBNEO_DEPENDENCIES = retroarch

define LIBRETRO_FBNEO_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/src/burner/libretro -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_FBNEO_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),fbneo_libretro.so)
endef

$(eval $(generic-package))
