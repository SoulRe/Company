#!/usr/bin/env bash
# Saves this PC's details as a table (opens in LibreOffice Writer) on the Desktop.
dmi=/sys/class/dmi/id
model=$(cat $dmi/product_name)
grep -qiE 'hp|hewlett' $dmi/sys_vendor && [[ $model != HP* ]] && model="HP $model"
cpu=$(lscpu | sed -n 's/^Model name: *//p' | head -n 1)
ram="$(free -b | awk '/^Mem:/ {printf "%.0f", $2/1073741824}') Ram"
# Internal drives only (no USB or removable)
disk=$(lsblk -dnbP -o SIZE,TRAN,TYPE,RM | while read -r line; do
    eval "$line"
    [ "$TYPE" = disk ] && [ "$RM" = 0 ] && [ "$TRAN" != usb ] && echo "$((SIZE / 1073741824))GB ${TRAN^^}"
done | paste -sd, -)
serial=$(sudo cat $dmi/product_serial)

# Wired adapter first, then Wi-Fi
mac=""
for n in /sys/class/net/en* /sys/class/net/eth* /sys/class/net/wl*; do
    [ -e "$n/device" ] && { mac=$(cat "$n/address"); break; }
done

dir=$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME")
file="$dir/asset-$serial.doc"
row() { echo "<tr><td align=\"center\">$1</td><td>$2</td></tr>"; }
{
    echo '<html><head><meta charset="utf-8"></head><body>'
    echo '<table border="1" cellspacing="0" cellpadding="6" width="650">'
    echo '<tr><th colspan="2" dir="rtl">&#1576;&#1610;&#1575;&#1606;&#1575;&#1578; &#1575;&#1604;&#1593;&#1607;&#1583;&#1577;</th></tr>'
    row "Model" "$model"
    row "CPU/Gen" "$cpu"
    row "Ram" "$ram"
    row "SSD/HDD" "$disk"
    row "Serial Number / Mac" "$serial / ${mac^^}"
    echo '</table></body></html>'
} > "$file"
echo "Saved to $file"
xdg-open "$file" >/dev/null 2>&1
