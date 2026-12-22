################################################################################
#
# external.mk - wczytuje receptury wszystkich pakietów drzewa RG40XXH-OS
#
################################################################################

# Wspólne makra rdzeni libretro muszą być zdefiniowane przed recepturami rdzeni
include $(BR2_EXTERNAL_RG40XXH_PATH)/package/libretro-cores/libretro-cores.mk
include $(sort $(filter-out %/libretro-cores.mk, \
	$(wildcard $(BR2_EXTERNAL_RG40XXH_PATH)/package/*/*.mk)))
