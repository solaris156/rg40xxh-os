################################################################################
#
# libretro-picodrive - Sega 32X / MD / MS
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_PICODRIVE_VERSION = dbdec263599e9aed2a845899ee7e2c32ee74ef0c
LIBRETRO_PICODRIVE_SITE = https://github.com/libretro/picodrive.git
LIBRETRO_PICODRIVE_SITE_METHOD = git
LIBRETRO_PICODRIVE_GIT_SUBMODULES = YES
LIBRETRO_PICODRIVE_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_PICODRIVE_DEPENDENCIES = retroarch

define LIBRETRO_PICODRIVE_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile.libretro \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix ARCH=aarch64
endef

define LIBRETRO_PICODRIVE_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),picodrive_libretro.so)
endef

$(eval $(generic-package))
