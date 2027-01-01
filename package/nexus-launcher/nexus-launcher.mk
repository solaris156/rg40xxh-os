################################################################################
# NEXUS Launcher - adapted for RG40XXH-OS
################################################################################
NEXUS_LAUNCHER_VERSION = 0.1.0
NEXUS_LAUNCHER_SITE = $(BR2_EXTERNAL_RG40XXH_PATH)/package/nexus-launcher/src
NEXUS_LAUNCHER_SITE_METHOD = local
NEXUS_LAUNCHER_DEPENDENCIES = sdl2 sdl2_ttf
NEXUS_LAUNCHER_LICENSE = MIT
NEXUS_LAUNCHER_LICENSE_FILES = LICENSE

define NEXUS_LAUNCHER_INSTALL_CONFIG
	$(INSTALL) -D -m 0644 $(@D)/systems.conf $(TARGET_DIR)/etc/nexus/systems.conf
	$(INSTALL) -D -m 0644 $(NEXUS_LAUNCHER_PKGDIR)/theme.conf $(TARGET_DIR)/etc/nexus/theme.conf
	$(INSTALL) -D -m 0755 $(NEXUS_LAUNCHER_PKGDIR)/S99nexus-launcher $(TARGET_DIR)/etc/init.d/S99nexus-launcher
	$(INSTALL) -D -m 0755 $(NEXUS_LAUNCHER_PKGDIR)/nexus-launcher-toggle $(TARGET_DIR)/usr/bin/nexus-launcher-toggle
endef
NEXUS_LAUNCHER_POST_INSTALL_TARGET_HOOKS += NEXUS_LAUNCHER_INSTALL_CONFIG
$(eval $(cmake-package))
