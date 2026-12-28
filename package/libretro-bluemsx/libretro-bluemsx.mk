################################################################################
#
# libretro-bluemsx - MSX / MSX2 / ColecoVision
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_BLUEMSX_VERSION = 75de53a3c851e1e951f09add6b59314cdf06b46b
LIBRETRO_BLUEMSX_SITE = $(call github,libretro,blueMSX-libretro,$(LIBRETRO_BLUEMSX_VERSION))
LIBRETRO_BLUEMSX_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_BLUEMSX_DEPENDENCIES = retroarch

define LIBRETRO_BLUEMSX_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_BLUEMSX_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),bluemsx_libretro.so)
endef

$(eval $(generic-package))
