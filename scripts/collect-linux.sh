#!/usr/bin/env bash
# Read-only Linux Live USB collector for Acer Swift 14 AI (Snapdragon X Elite)
# Collects diagnostics only; never modifies partitions, ESP, or firmware.
set -euo pipefail

OUT_DIR="${1:-./reports/linux-raw}"
mkdir -p "$OUT_DIR"

echo "=== Model & Kernel ===" > "$OUT_DIR/system_info.txt"
uname -a >> "$OUT_DIR/system_info.txt"
[ -r /proc/device-tree/model ] && tr -d '\0' < /proc/device-tree/model >> "$OUT_DIR/system_info.txt" && echo >> "$OUT_DIR/system_info.txt"
[ -r /proc/device-tree/compatible ] && tr '\0' ' ' < /proc/device-tree/compatible >> "$OUT_DIR/system_info.txt" && echo >> "$OUT_DIR/system_info.txt"

sudo dmesg > "$OUT_DIR/dmesg.txt" 2>&1 || true
lsblk -o NAME,SIZE,TYPE,FSTYPE,PARTTYPENAME,PARTLABEL > "$OUT_DIR/lsblk.txt" 2>&1 || true
sudo sgdisk -p /dev/nvme0n1 > "$OUT_DIR/nvme_gpt.txt" 2>&1 || true
ls -laR /lib/firmware/qcom /lib/firmware/ath12k > "$OUT_DIR/linux_firmware_list.txt" 2>&1 || true
grep -H . /sys/class/power_supply/*/{type,status,capacity} > "$OUT_DIR/power_supply.txt" 2>&1 || true
grep -H . /sys/class/backlight/*/{max_brightness,brightness} > "$OUT_DIR/backlight.txt" 2>&1 || true
grep -H . /sys/bus/i2c/devices/*/name > "$OUT_DIR/i2c_devices.txt" 2>&1 || true

echo "Done. Review files in $OUT_DIR and remove any serials/UUIDs before committing."
