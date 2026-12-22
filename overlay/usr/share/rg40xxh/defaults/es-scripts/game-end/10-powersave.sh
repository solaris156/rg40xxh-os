#!/bin/sh
# ES-DE: po zakończeniu gry - powrót do oszczędnych governorów.
for c in /sys/devices/system/cpu/cpufreq/policy*; do
	echo schedutil > "$c/scaling_governor" 2>/dev/null
done
for g in /sys/class/devfreq/*.gpu; do
	echo simple_ondemand > "$g/governor" 2>/dev/null
done
exit 0
