#!/usr/bin/env bash
# Saves this PC's details to a text file on the Desktop.
dmi=/sys/class/dmi/id
model=$(cat $dmi/product_name)
grep -qiE 'hp|hewlett' $dmi/sys_vendor && [[ $model != HP* ]] && model="HP $model"
cpu=$(lscpu | sed -n 's/^Model name: *//p' | head -n 1)
# Installed memory modules, not the smaller usable amount
ram="$(sudo dmidecode -t memory | awk '/^\tSize: [0-9]+ GB/ {g+=$2} /^\tSize: [0-9]+ MB/ {g+=$2/1024} END {print g}')GB"
# Internal drives only (no USB or removable)
disk=$(lsblk -dnbP -o SIZE,TRAN,TYPE,RM | while read -r line; do
    eval "$line"
    [ "$TYPE" = disk ] && [ "$RM" = 0 ] && [ "$TRAN" != usb ] && echo "$(((SIZE + 500000000) / 1000000000))GB ${TRAN^^}"
done | paste -sd, -)
serial=$(sudo cat $dmi/product_serial)

# Wired adapter first, then Wi-Fi
mac=""
for n in /sys/class/net/en* /sys/class/net/eth* /sys/class/net/wl*; do
    [ -e "$n/device" ] && { mac=$(cat "$n/address"); break; }
done

dir=$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME")
file="$dir/asset-$serial.txt"
{
    echo "بيانات العهدة"
    echo "Model: $model"
    echo "CPU/Gen: $cpu"
    echo "Ram: $ram"
    echo "SSD/HDD: $disk"
    echo "Serial Number / Mac: $serial / ${mac^^}"
} > "$file"
echo "Saved to $file"
xdg-open "$file" >/dev/null 2>&1
