#!/bin/sh
# ES-DE: przed uruchomieniem gry - CPU i GPU w tryb wydajności,
# zwolnienie pamięci podręcznej (więcej wolnego RAM dla emulatora).
for c in /sys/devices/system/cpu/cpufreq/policy*; do
	echo performance > "$c/scaling_governor" 2>/dev/null
done
for g in /sys/class/devfreq/*.gpu; do
	echo performance > "$g/governor" 2>/dev/null
done
sync
echo 1 > /proc/sys/vm/drop_caches 2>/dev/null
exit 0
