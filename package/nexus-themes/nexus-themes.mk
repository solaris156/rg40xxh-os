################################################################################
# NEXUS Themes - persistent theme profiles for NEXUS Launcher
################################################################################
NEXUS_THEMES_VERSION = 1.0
NEXUS_THEMES_SITE = $(BR2_EXTERNAL_RG40XXH_PATH)/package/nexus-themes/src
NEXUS_THEMES_SITE_METHOD = local
NEXUS_THEMES_LICENSE = MIT

define NEXUS_THEMES_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nexus-theme $(TARGET_DIR)/usr/bin/nexus-theme
	$(INSTALL) -d $(TARGET_DIR)/usr/share/nexus/themes
	$(INSTALL) -m 0644 $(@D)/themes/*.conf $(TARGET_DIR)/usr/share/nexus/themes/
endef

$(eval $(generic-package))
