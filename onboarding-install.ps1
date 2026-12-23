# Personal app installer. Edit this list as needed.
# Find IDs with:  winget search <name>
$apps = @(
    "Google.Chrome"
    "Mozilla.Firefox"
    "Discord.Discord"
    "SlackTechnologies.Slack"
    "Microsoft.Teams"
    "VideoLAN.VLC"
    "RARLab.WinRAR"
    "ArtCraft.PdfCraft"
    "Bitdefender.Bitdefender"
    "Tailscale.Tailscale"
    "RustDesk.RustDesk"
    # Free Cam: no winget ID found, link is printed at the end
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Error "winget not found. Install 'App Installer' from the Microsoft Store."
    return
}

# Names as shown in Windows "Installed apps", to catch copies winget doesn't recognise
$names = @{
    "Google.Chrome"           = "Google Chrome*"
    "Mozilla.Firefox"         = "Mozilla Firefox*"
    "Discord.Discord"         = "Discord"
    "SlackTechnologies.Slack" = "Slack*"
    "Microsoft.Teams"         = "Microsoft Teams"
    "VideoLAN.VLC"            = "VLC media player*"
    "RARLab.WinRAR"           = "WinRAR*"
    "ArtCraft.PdfCraft"       = "PdfCraft*"
    "Bitdefender.Bitdefender" = "Bitdefender*"
    "Tailscale.Tailscale"     = "Tailscale*"
    "RustDesk.RustDesk"       = "RustDesk*"
}
$uninstall = "Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
$installed = (Get-ItemProperty "HKLM:\$uninstall", "HKCU:\$uninstall",
    "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue).DisplayName

$failed = @()

foreach ($app in $apps) {
    $found = $names[$app] -and ($installed -like $names[$app])
    if ($app -eq "Microsoft.Teams" -and (Get-AppxPackage MSTeams)) { $found = $true }
    if (-not $found) {
        winget list --id $app -e --accept-source-agreements | Out-Null
        $found = $LASTEXITCODE -eq 0
    }
    if ($found) {
        Write-Host "$app is already installed, skipping." -ForegroundColor Yellow
        continue
    }

    Write-Host "Installing $app..." -ForegroundColor Cyan
    winget install --id $app -e --source winget --silent `
        --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { $failed += $app }
}

Write-Host "Get Free Cam here (Ctrl+click): https://www.freescreenrecording.com/" -ForegroundColor Cyan

if ($failed) {
    Write-Host "Failed: $($failed -join ', ')" -ForegroundColor Red
    return
}
Write-Host "All apps are ready." -ForegroundColor Green
