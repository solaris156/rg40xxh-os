################################################################################
#
# freeimage
#
################################################################################

FREEIMAGE_VERSION = 3.18.0
FREEIMAGE_SITE = https://downloads.sourceforge.net/project/freeimage/Source%20Distribution/$(FREEIMAGE_VERSION)
FREEIMAGE_SOURCE = FreeImage$(subst .,,$(FREEIMAGE_VERSION)).zip
FREEIMAGE_LICENSE = GPL-2.0 or GPL-3.0 or FreeImage Public License
FREEIMAGE_LICENSE_FILES = license-gplv2.txt license-gplv3.txt license-fi.txt
FREEIMAGE_CPE_ID_VENDOR = freeimage_project
FREEIMAGE_INSTALL_STAGING = YES

# Archiwum zip zawiera katalog FreeImage/ - przenosimy jego zawartość do $(@D)
define FREEIMAGE_EXTRACT_CMDS
	$(UNZIP) $(FREEIMAGE_DL_DIR)/$(FREEIMAGE_SOURCE) -d $(@D)
	mv $(@D)/FreeImage/* $(@D)
	rmdir $(@D)/FreeImage
endef

# Instalacja bez "-o root -g root" (Buildroot nie działa jako root)
define FREEIMAGE_FIX_INSTALL
	$(SED) 's/-o root -g root//' $(@D)/Makefile.gnu
endef
FREEIMAGE_POST_PATCH_HOOKS += FREEIMAGE_FIX_INSTALL

# Dołączone biblioteki (libpng, libjpeg, LibJXR, OpenEXR) to stary kod:
#  - wymuszamy C11/C++14 (GCC 15 domyślnie używa C23 i C++17),
#  - wyłączamy NEON w libpng (pliki arm/*.c nie są w Makefile.srcs).
# Przetestowano kompilację skrośną aarch64 (GCC 12) z tymi flagami.
FREEIMAGE_CFLAGS = $(TARGET_CFLAGS) -fPIC -fexceptions -fvisibility=hidden \
	-std=gnu11 -DPNG_ARM_NEON_OPT=0 \
	-Wno-implicit-function-declaration -Wno-int-conversion \
	-Wno-incompatible-pointer-types
FREEIMAGE_CXXFLAGS = $(TARGET_CXXFLAGS) -fPIC -fexceptions -fvisibility=hidden \
	-std=c++14 -Wno-ctor-dtor-privacy -Wno-narrowing -DPNG_ARM_NEON_OPT=0

# Uwaga: CFLAGS przekazujemy przez środowisko (nie linię poleceń make),
# bo Makefile.gnu dopisuje do nich własne -I i -D przez "+=".
define FREEIMAGE_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) \
		CFLAGS="$(FREEIMAGE_CFLAGS)" CXXFLAGS="$(FREEIMAGE_CXXFLAGS)" \
		$(MAKE) -C $(@D) -f Makefile.gnu FreeImage
endef

define FREEIMAGE_INSTALL_STAGING_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) -f Makefile.gnu \
		DESTDIR=$(STAGING_DIR) install
endef

define FREEIMAGE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/libfreeimage-$(FREEIMAGE_VERSION).so \
		$(TARGET_DIR)/usr/lib/libfreeimage-$(FREEIMAGE_VERSION).so
	ln -sf libfreeimage-$(FREEIMAGE_VERSION).so $(TARGET_DIR)/usr/lib/libfreeimage.so.3
	ln -sf libfreeimage.so.3 $(TARGET_DIR)/usr/lib/libfreeimage.so
endef

$(eval $(generic-package))
