#!/bin/sh
# ES-DE: przy wyjściu/restarcie/wyłączeniu - zapis głośności i jasności.
alsactl -f /userdata/system/.asound.state store 2>/dev/null
for b in /sys/class/backlight/*; do
	cat "$b/brightness" > /userdata/system/.brightness 2>/dev/null && break
done
sync
exit 0
