################################################################################
#
# libretro-mupen64plus-next - Nintendo 64
# PLIK GENEROWANY przez scripts/gen-libretro-cores.py - nie edytuj ręcznie,
# zmień package/libretro-cores/cores.tsv i uruchom generator ponownie.
#
################################################################################

LIBRETRO_MUPEN64PLUS_NEXT_VERSION = 8623e490a8773fcb6c10f424cebbdb0ac44e88ea
LIBRETRO_MUPEN64PLUS_NEXT_SITE = $(call github,libretro,mupen64plus-libretro-nx,$(LIBRETRO_MUPEN64PLUS_NEXT_VERSION))
LIBRETRO_MUPEN64PLUS_NEXT_LICENSE = rozne (patrz repozytorium rdzenia)
LIBRETRO_MUPEN64PLUS_NEXT_DEPENDENCIES = retroarch

define LIBRETRO_MUPEN64PLUS_NEXT_BUILD_CMDS
	$(LIBRETRO_CORE_MAKE_ENV) $(MAKE) -C $(@D)/. -f Makefile \
		$(LIBRETRO_CORE_MAKE_OPTS) platform=unix ARCH=aarch64 WITH_DYNAREC=aarch64 FORCE_GLES3=1 GLES3=1 HAVE_NEON=1
endef

define LIBRETRO_MUPEN64PLUS_NEXT_INSTALL_TARGET_CMDS
	$(call LIBRETRO_CORE_INSTALL,$(@D),mupen64plus_next_libretro.so)
endef

$(eval $(generic-package))
