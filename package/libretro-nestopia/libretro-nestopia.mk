################################################################################
#
# libretro-nestopia - Nintendo NES / FDS
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_NESTOPIA_VERSION = d071ee07c39b5501bb7de5122beae05e11649fc6
LIBRETRO_NESTOPIA_SITE = $(call github,libretro,nestopia,$(LIBRETRO_NESTOPIA_VERSION))
LIBRETRO_NESTOPIA_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_NESTOPIA_DEPENDENCIES = retroarch

define LIBRETRO_NESTOPIA_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/libretro -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_NESTOPIA_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),nestopia_libretro.so)
endef

$(eval $(generic-package))
