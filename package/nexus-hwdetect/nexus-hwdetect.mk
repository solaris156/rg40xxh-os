################################################################################
# NEXUS Hardware Detection - read-only inventory and driver diagnostics
################################################################################
NEXUS_HWDETECT_VERSION = 1.0
NEXUS_HWDETECT_SITE = $(BR2_EXTERNAL_RG40XXH_PATH)/package/nexus-hwdetect/src
NEXUS_HWDETECT_SITE_METHOD = local
NEXUS_HWDETECT_LICENSE = MIT

define NEXUS_HWDETECT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/nexus-hwdetect $(TARGET_DIR)/usr/bin/nexus-hwdetect
endef

$(eval $(generic-package))
