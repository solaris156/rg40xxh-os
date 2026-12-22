################################################################################
#
# retroarch-assets
#
################################################################################

RETROARCH_ASSETS_VERSION = dd61d066d981ee34a7dc9ca56d98b78dcaa30855
RETROARCH_ASSETS_SITE = $(call github,libretro,retroarch-assets,$(RETROARCH_ASSETS_VERSION))
RETROARCH_ASSETS_LICENSE = CC-BY-4.0
RETROARCH_ASSETS_LICENSE_FILES = COPYING

# Wybrane katalogi - pełne repozytorium zajmuje kilkaset MB
RETROARCH_ASSETS_DIRS = ozone rgui glui fonts sounds pkg xmb/monochrome

define RETROARCH_ASSETS_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/usr/share/retroarch/assets/xmb
	$(foreach d,$(RETROARCH_ASSETS_DIRS),\
		cp -a $(@D)/$(d) $(TARGET_DIR)/usr/share/retroarch/assets/$(dir $(d))$(sep))
	find $(TARGET_DIR)/usr/share/retroarch/assets -name '*.svg' -delete
	find $(TARGET_DIR)/usr/share/retroarch/assets -name 'src' -type d -prune -exec rm -rf {} +
endef

$(eval $(generic-package))
