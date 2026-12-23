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
    # Free Cam: no winget ID found, link is printed at the end
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Error "winget not found. Install 'App Installer' from the Microsoft Store."
    return
}

$failed = @()

foreach ($app in $apps) {
    winget list --id $app -e --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -eq 0) {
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
