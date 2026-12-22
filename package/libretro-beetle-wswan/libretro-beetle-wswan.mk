################################################################################
#
# libretro-beetle-wswan - WonderSwan / WonderSwan Color
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_BEETLE_WSWAN_VERSION = 4b01295838ea89e3f1355bbe4cb5cf98aa6108cd
LIBRETRO_BEETLE_WSWAN_SITE = $(call github,libretro,beetle-wswan-libretro,$(LIBRETRO_BEETLE_WSWAN_VERSION))
LIBRETRO_BEETLE_WSWAN_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_BEETLE_WSWAN_DEPENDENCIES = retroarch

define LIBRETRO_BEETLE_WSWAN_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix
endef

define LIBRETRO_BEETLE_WSWAN_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mednafen_wswan_libretro.so)
endef

$(eval $(generic-package))
