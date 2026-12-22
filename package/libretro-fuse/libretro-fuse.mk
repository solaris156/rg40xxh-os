################################################################################
#
# libretro-fuse - ZX Spectrum
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_FUSE_VERSION = 17dc5532aa29448a764a922a1b99f57d5e308dde
LIBRETRO_FUSE_SITE = $(call github,libretro,fuse-libretro,$(LIBRETRO_FUSE_VERSION))
LIBRETRO_FUSE_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_FUSE_DEPENDENCIES = retroarch

define LIBRETRO_FUSE_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_FUSE_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),fuse_libretro.so)
endef

$(eval $(generic-package))
