################################################################################
#
# libretro-core-info
#
################################################################################

LIBRETRO_CORE_INFO_VERSION = 949b1ff9db5ff6790e78c874c6a16dbe5cf3bb21
LIBRETRO_CORE_INFO_SITE = $(call github,libretro,libretro-core-info,$(LIBRETRO_CORE_INFO_VERSION))
LIBRETRO_CORE_INFO_LICENSE = MIT
LIBRETRO_CORE_INFO_LICENSE_FILES = COPYING

define LIBRETRO_CORE_INFO_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/libretro/info
	$(INSTALL) -m 0644 $(@D)/*.info $(TARGET_DIR)/usr/share/libretro/info/
endef

$(eval $(generic-package))
