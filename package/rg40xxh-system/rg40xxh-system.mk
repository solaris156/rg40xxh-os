################################################################################
#
# rg40xxh-system - narzędzia systemowe RG40XXH-OS (źródła lokalne)
#
################################################################################

RG40XXH_SYSTEM_VERSION = 1.0
RG40XXH_SYSTEM_SITE = $(BR2_EXTERNAL_RG40XXH_PATH)/package/rg40xxh-system
RG40XXH_SYSTEM_SITE_METHOD = local
RG40XXH_SYSTEM_LICENSE = GPL-2.0+

RG40XXH_SYSTEM_SCRIPTS = \
	rg40xxh-firstboot rg40xxh-frontend rg40xxh-volume rg40xxh-hdmi \
	rg40xxh-suspend rg40xxh-killemu rg40xxh-panel rg40xxh-update

define RG40XXH_SYSTEM_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) -Wall -Wextra \
		-o $(@D)/rg40xxh-hotkeyd $(@D)/src/rg40xxh-hotkeyd.c
endef

define RG40XXH_SYSTEM_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/rg40xxh-hotkeyd $(TARGET_DIR)/usr/bin/rg40xxh-hotkeyd
	$(foreach s,$(RG40XXH_SYSTEM_SCRIPTS),
		$(INSTALL) -D -m 0755 $(@D)/files/$(s) $(TARGET_DIR)/usr/bin/$(s)
	)
	# Zamiennik "shutdown" dla ES-DE (BusyBox init nie dostarcza shutdown)
	$(INSTALL) -D -m 0755 $(@D)/files/shutdown $(TARGET_DIR)/usr/sbin/shutdown
endef

$(eval $(generic-package))
