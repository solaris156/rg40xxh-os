################################################################################
#
# libretro-cores - wspólne makra dla pakietów libretro-*
#
# Ten plik nie definiuje pakietu; dostarcza zmienne używane przez
# wygenerowane receptury package/libretro-*/libretro-*.mk.
#
################################################################################

# Flagi optymalizacji pod Cortex-A53 (Allwinner H700)
LIBRETRO_CORE_CFLAGS = $(TARGET_CFLAGS) -O2 -fPIC -mcpu=cortex-a53 -mtune=cortex-a53 \
	-DNDEBUG -Wno-error -Wno-incompatible-pointer-types -Wno-implicit-function-declaration \
	-Wno-int-conversion
LIBRETRO_CORE_CXXFLAGS = $(TARGET_CXXFLAGS) -O2 -fPIC -mcpu=cortex-a53 -mtune=cortex-a53 \
	-DNDEBUG -Wno-error
LIBRETRO_CORE_LDFLAGS = $(TARGET_LDFLAGS) -shared -Wl,--no-undefined -Wl,--as-needed

# Środowisko kompilacji skrośnej (cross)
LIBRETRO_CORE_MAKE_ENV = \
	$(TARGET_MAKE_ENV) \
	CC="$(TARGET_CC)" \
	CXX="$(TARGET_CXX)" \
	AR="$(TARGET_AR)" \
	LD="$(TARGET_CXX)" \
	RANLIB="$(TARGET_RANLIB)" \
	STRIP="$(TARGET_STRIP)" \
	PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)"

# Opcje przekazywane do Makefile rdzeni (część rdzeni nadpisuje CFLAGS,
# dlatego przekazujemy je w linii poleceń make). Uwaga: -Wl,--no-undefined
# psuje kilka rdzeni, więc w LDFLAGS dla make zostawiamy tylko flagi bazowe.
LIBRETRO_CORE_MAKE_OPTS = \
	CC="$(TARGET_CC)" \
	CXX="$(TARGET_CXX)" \
	AR="$(TARGET_AR)" \
	GIT_VERSION=" " \
	-j$(PARALLEL_JOBS)

# Instalacja: $(1) = katalog źródeł, $(2) = nazwa pliku .so.
# Wyszukujemy plik w całym drzewie (CMake buduje w buildroot-build/).
define LIBRETRO_CORE_INSTALL
	$(INSTALL) -d $(TARGET_DIR)/usr/lib/libretro
	so=$$(find $(1) -name '$(2)' -type f | head -n1); \
	test -n "$$so" || { echo "Nie znaleziono $(2) w $(1)"; exit 1; }; \
	$(INSTALL) -m 0644 "$$so" $(TARGET_DIR)/usr/lib/libretro/$(2)
endef
