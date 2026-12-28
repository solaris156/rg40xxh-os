################################################################################
#
# retroarch
#
# Receptura wzorowana na batocera.linux i KNULLI, uproszczona pod jeden
# cel: Allwinner H700 (Cortex-A53, Mali-G31/Panfrost), KMS/DRM, GLES 3.1.
#
################################################################################

RETROARCH_VERSION = 1.22.2
RETROARCH_SITE = $(call github,libretro,RetroArch,v$(RETROARCH_VERSION))
RETROARCH_LICENSE = GPL-3.0+
RETROARCH_LICENSE_FILES = COPYING
RETROARCH_DEPENDENCIES = host-pkgconf zlib flac libdrm alsa-lib freetype \
	libgles libegl
# Instalacja do staging przydaje się przy debugowaniu (gdb)
RETROARCH_INSTALL_STAGING = YES

# Konfiguracja bez X11/Wayland: tylko KMS/DRM + EGL + GLES3.1.
# Nie włączamy --enable-opengles3_2 (psuje część rdzeni, uwaga z batocera).
RETROARCH_CONF_OPTS = \
	--prefix=/usr \
	--disable-oss --disable-qt --disable-x11 --disable-wayland \
	--disable-pulse --disable-jack --disable-discord --disable-cdrom \
	--disable-vulkan --disable-opengl --disable-builtinzlib \
	--enable-threads --enable-kms --enable-egl --enable-alsa \
	--enable-opengles --enable-opengles3 --enable-opengles3_1 \
	--enable-ozone --enable-xmb --enable-rgui --enable-materialui \
	--enable-flac --enable-zlib --enable-freetype \
	--enable-networking --enable-translate \
	--disable-update_cores --disable-update_assets --disable-update_core_info

RETROARCH_TARGET_CFLAGS = -DEGL_NO_X11 -mcpu=cortex-a53

ifeq ($(BR2_PACKAGE_UDEV),y)
RETROARCH_DEPENDENCIES += udev
RETROARCH_CONF_OPTS += --enable-udev
else
RETROARCH_CONF_OPTS += --disable-udev
endif

ifeq ($(BR2_PACKAGE_FFMPEG),y)
RETROARCH_DEPENDENCIES += ffmpeg
RETROARCH_CONF_OPTS += --enable-ffmpeg
else
RETROARCH_CONF_OPTS += --disable-ffmpeg
endif

ifeq ($(BR2_PACKAGE_SDL2),y)
RETROARCH_DEPENDENCIES += sdl2
RETROARCH_CONF_OPTS += --enable-sdl2
else
RETROARCH_CONF_OPTS += --disable-sdl2
endif

ifeq ($(BR2_PACKAGE_LUA),y)
RETROARCH_DEPENDENCIES += lua
RETROARCH_CONF_OPTS += --enable-lua
endif

# configure RetroArcha to własny skrypt (qb), a nie autotools.
define RETROARCH_CONFIGURE_CMDS
	(cd $(@D); rm -rf config.cache; \
		$(TARGET_CONFIGURE_ARGS) \
		$(TARGET_CONFIGURE_OPTS) \
		CFLAGS="$(TARGET_CFLAGS) $(RETROARCH_TARGET_CFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS) -lc" \
		CROSS_COMPILE="$(HOST_DIR)/bin/" \
		./configure $(RETROARCH_CONF_OPTS) \
	)
endef

define RETROARCH_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D) \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" LD="$(TARGET_LD)"
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D)/gfx/video_filters \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" LD="$(TARGET_LD)"
	$(TARGET_MAKE_ENV) $(TARGET_CONFIGURE_OPTS) $(MAKE) -C $(@D)/libretro-common/audio/dsp_filters \
		CC="$(TARGET_CC)" CXX="$(TARGET_CXX)" LD="$(TARGET_LD)"
endef

define RETROARCH_INSTALL_STAGING_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) CXX="$(TARGET_CXX)" -C $(@D) DESTDIR=$(STAGING_DIR) install
endef

# Filtry wideo/audio instalujemy w miejscu, którego szuka nasza konfiguracja
# (/usr/share/retroarch/filters/{video,audio}).
define RETROARCH_INSTALL_TARGET_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) CXX="$(TARGET_CXX)" -C $(@D) DESTDIR=$(TARGET_DIR) install
	$(INSTALL) -d $(TARGET_DIR)/usr/share/retroarch/filters/video \
		$(TARGET_DIR)/usr/share/retroarch/filters/audio
	cp $(@D)/gfx/video_filters/*.so $(@D)/gfx/video_filters/*.filt \
		$(TARGET_DIR)/usr/share/retroarch/filters/video/
	cp $(@D)/libretro-common/audio/dsp_filters/*.so \
		$(@D)/libretro-common/audio/dsp_filters/*.dsp \
		$(TARGET_DIR)/usr/share/retroarch/filters/audio/
	rm -f $(TARGET_DIR)/etc/retroarch.cfg
	rm -rf $(TARGET_DIR)/usr/share/pixmaps $(TARGET_DIR)/usr/share/applications \
		$(TARGET_DIR)/usr/share/metainfo
endef

$(eval $(generic-package))
