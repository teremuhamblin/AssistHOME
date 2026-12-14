ASSISTHOME_SERVICE_VERSION = 1.0.0
ASSISTHOME_SERVICE_SITE = $(BR2_EXTERNAL_ASSISTHOME_PATH)/board/assisthome/common
ASSISTHOME_SERVICE_SITE_METHOD = local

define ASSISTHOME_SERVICE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/overlay/etc/systemd/system/assisthome.service \
		$(TARGET_DIR)/etc/systemd/system/assisthome.service
endef

$(eval $(generic-package))
