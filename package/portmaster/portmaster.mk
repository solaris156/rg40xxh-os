################################################################################
#
# portmaster
#
################################################################################

PORTMASTER_VERSION = 2026.12.16-1557
PORTMASTER_SOURCE = PortMaster.zip
PORTMASTER_SITE = https://github.com/PortsMaster/PortMaster-GUI/releases/download/$(PORTMASTER_VERSION)
PORTMASTER_LICENSE = MIT
# Archiwum instalujemy w całości (rozpakowanie następuje na urządzeniu),
# więc nie rozpakowujemy go podczas budowania.
define PORTMASTER_EXTRACT_CMDS
	cp $(PORTMASTER_DL_DIR)/$(PORTMASTER_SOURCE) $(@D)/
endef

define PORTMASTER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/PortMaster.zip \
		$(TARGET_DIR)/usr/share/portmaster/PortMaster.zip
	echo "$(PORTMASTER_VERSION)" > $(TARGET_DIR)/usr/share/portmaster/version
	$(INSTALL) -D -m 0755 $(PORTMASTER_PKGDIR)/portmaster-install \
		$(TARGET_DIR)/usr/bin/portmaster-install
endef

$(eval $(generic-package))
