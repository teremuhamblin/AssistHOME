BR := $(CURDIR)/buildroot
EXT := $(CURDIR)
OUT := $(CURDIR)/output

%_defconfig:
	$(MAKE) -C $(BR) BR2_EXTERNAL=$(EXT) O=$(OUT)/$* assisthome_$*_defconfig

x86_64:
	$(MAKE) -C $(BR) BR2_EXTERNAL=$(EXT) O=$(OUT)/x86_64 assisthome_x86_64_defconfig
	$(MAKE) -C $(OUT)/x86_64
