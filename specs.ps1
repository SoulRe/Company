# Saves this PC's details as a table (opens in Word) on the Desktop.
$cs = Get-CimInstance Win32_ComputerSystem
$cpu = (Get-CimInstance Win32_Processor).Name
$ram = "$([math]::Round($cs.TotalPhysicalMemory / 1GB)) Ram"
$disk = (Get-Disk | Where-Object BusType -ne 'USB' |
    ForEach-Object { "$([math]::Floor($_.Size / 1GB))GB $($_.BusType)" }) -join ', '
$serial = (Get-CimInstance Win32_BIOS).SerialNumber
# Wired adapter first, then Wi-Fi
$mac = (Get-NetAdapter -Physical | Sort-Object { $_.PhysicalMediaType -ne '802.3' } | Select-Object -First 1).MacAddress

$rows = @(
    ,@("Model", $cs.Model.Trim())
    ,@("CPU/Gen", $cpu)
    ,@("Ram", $ram)
    ,@("SSD/HDD", $disk)
    ,@("Serial Number / Mac", "$serial / $mac")
)
if ($cs.Manufacturer -match 'HP|Hewlett' -and $rows[0][1] -notmatch '^HP') { $rows[0][1] = "HP $($rows[0][1])" }

# Arabic title written as HTML codes so it survives download
$title = "&#1576;&#1610;&#1575;&#1606;&#1575;&#1578; &#1575;&#1604;&#1593;&#1607;&#1583;&#1577;"
$body = ($rows | ForEach-Object { "<tr><td align='center'>$($_[0])</td><td>$($_[1])</td></tr>" }) -join "`n"
$html = @"
<html><head><meta charset="utf-8"></head><body>
<table border="1" cellspacing="0" cellpadding="6" width="650" style="border-collapse:collapse">
<tr><th colspan="2" dir="rtl">$title</th></tr>
$body
</table></body></html>
"@

$file = Join-Path ([Environment]::GetFolderPath('Desktop')) "asset-$serial.doc"
$html | Set-Content $file -Encoding UTF8
Invoke-Item $file
