#!/bin/sh
# Read-only RG40XX H hardware inventory. No writes to sysfs, GPIO, UART or config.
set -u

section() { printf '\n===== %s =====\n' "$1"; }
read_file() {
    if [ -r "$1" ]; then
        printf '%s: ' "$1"
        tr '\000' ' ' < "$1" 2>/dev/null
        printf '\n'
    else
        printf '%s: unavailable\n' "$1"
    fi
}

section "IDENTITY"
uname -a 2>/dev/null || true
read_file /proc/device-tree/model
read_file /proc/device-tree/compatible

section "CPU AND MEMORY"
grep -E '^(processor|Hardware|Revision|Model name|Features)' /proc/cpuinfo 2>/dev/null | head -n 24 || true
grep -E '^(MemTotal|MemAvailable|SwapTotal):' /proc/meminfo 2>/dev/null || true

section "BOOT AND DEVICE TREE"
cat /proc/cmdline 2>/dev/null || true
for d in /sys/firmware/devicetree/base /proc/device-tree; do
    [ -d "$d" ] && echo "Device tree present: $d"
done
find /sys/firmware/devicetree/base -maxdepth 3 -type d 2>/dev/null | grep -Ei 'uart|i2c|spi|led|pwm|panel|display|gpio|regulator' | head -n 100 || true

section "DISPLAY AND GPU"
for d in /sys/class/drm/card* /sys/class/backlight/*; do
    [ -e "$d" ] || continue
    ls -ld "$d" 2>/dev/null
    [ -r "$d/status" ] && read_file "$d/status"
    [ -r "$d/brightness" ] && read_file "$d/brightness"
done
for f in /sys/kernel/debug/dri/*/name; do [ -r "$f" ] && read_file "$f"; done

section "INPUT"
for d in /sys/class/input/event*/device/name; do [ -r "$d" ] && read_file "$d"; done
for d in /sys/class/input/js*/device/name; do [ -r "$d" ] && read_file "$d"; done

section "AUDIO"
for f in /proc/asound/cards /proc/asound/pcm; do
    if [ -r "$f" ]; then echo "--- $f"; cat "$f"; fi
done

section "POWER"
for d in /sys/class/power_supply/*; do
    [ -d "$d" ] || continue
    echo "--- $d"
    for f in type status present online capacity voltage_now current_now charge_now charge_full health; do
        [ -r "$d/$f" ] && read_file "$d/$f"
    done
done

section "WIRELESS"
for d in /sys/class/net/*; do [ -e "$d" ] && basename "$d"; done
if command -v rfkill >/dev/null 2>&1; then rfkill list 2>/dev/null || true; fi
if command -v iw >/dev/null 2>&1; then iw dev 2>/dev/null || true; fi

section "UART AND LED CLASS"
for d in /sys/class/tty/ttyS*; do [ -e "$d" ] && ls -ld "$d" 2>/dev/null; done
for d in /sys/class/leds/*; do
    [ -d "$d" ] || continue
    echo "--- $d"
    for f in brightness max_brightness trigger; do [ -r "$d/$f" ] && read_file "$d/$f"; done
done
for d in /dev/ttyS*; do [ -e "$d" ] && ls -l "$d"; done

section "DRIVER AND KERNEL LOG HINTS"
dmesg 2>/dev/null | grep -Ei 'sunxi|h700|drm|panel|lcd|backlight|gpio|uart|bluetooth|brcm|rtl|rtw|axp|battery|regulator|audio|snd' | tail -n 180 || true

section "END"
echo "Read-only report complete. Review for serial numbers or other identifiers before sharing publicly."
