# Środowisko wspólne dla powłoki i frontendu RG40XXH-OS
export HOME=/userdata/system
export XDG_CONFIG_HOME=/userdata/system/.config
export XDG_RUNTIME_DIR=/run/rg40xxh
export ESDE_APPDATA_DIR=/userdata/system/ES-DE
# SDL: KMS/DRM, dźwięk ALSA, mapowanie pada H700 (etykiety jak na obudowie)
export SDL_VIDEODRIVER=kmsdrm
export SDL_AUDIODRIVER=alsa
export SDL_GAMECONTROLLERCONFIG_FILE=/usr/share/rg40xxh/gamecontrollerdb.txt
export LANG=pl_PL.UTF-8
