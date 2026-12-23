# Saves this PC's details to a text file on the Desktop. Sizes are as sold (512GB, not 476GB).
$cs = Get-CimInstance Win32_ComputerSystem
$cpu = (Get-CimInstance Win32_Processor).Name
$ram = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum / 1GB
$disk = (Get-Disk | Where-Object BusType -ne 'USB' |
    ForEach-Object { "$([math]::Round($_.Size / 1e9))GB $($_.BusType)" }) -join ', '
$serial = (Get-CimInstance Win32_BIOS).SerialNumber
$mac = (Get-NetAdapter -Physical | Sort-Object { $_.PhysicalMediaType -ne '802.3' } | Select-Object -First 1).MacAddress
$file = Join-Path ([Environment]::GetFolderPath('Desktop')) "asset_$env:COMPUTERNAME.txt"
@(
    $env:COMPUTERNAME
    "$($cs.Manufacturer) $($cs.Model)"
    $cpu
    "${ram}GB"
    $disk
    "$serial / $mac"
) | Set-Content $file -Encoding UTF8
notepad $file
