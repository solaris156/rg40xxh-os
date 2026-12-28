################################################################################
#
# libretro-dosbox-pure - MS-DOS
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_DOSBOX_PURE_VERSION = e39497e7c2a32c67c26e6598dd14f6d58c384bfd
LIBRETRO_DOSBOX_PURE_SITE = $(call github,libretro,dosbox-pure,$(LIBRETRO_DOSBOX_PURE_VERSION))
LIBRETRO_DOSBOX_PURE_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_DOSBOX_PURE_DEPENDENCIES = retroarch

define LIBRETRO_DOSBOX_PURE_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_DOSBOX_PURE_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),dosbox_pure_libretro.so)
endef

$(eval $(generic-package))
