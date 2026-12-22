################################################################################
#
# libretro-pcsx-rearmed - Sony PlayStation
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_PCSX_REARMED_VERSION = e18c57469424764a191275868fa292da5899cb42
LIBRETRO_PCSX_REARMED_SITE = $(call github,libretro,pcsx_rearmed,$(LIBRETRO_PCSX_REARMED_VERSION))
LIBRETRO_PCSX_REARMED_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_PCSX_REARMED_DEPENDENCIES = retroarch

define LIBRETRO_PCSX_REARMED_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=h5
endef

define LIBRETRO_PCSX_REARMED_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),pcsx_rearmed_libretro.so)
endef

$(eval $(generic-package))
