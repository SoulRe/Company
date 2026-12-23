# Interactive app installer for Windows (winget).

function Install-Apps {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Error "winget not found. Install 'App Installer' from the Microsoft Store."
        return
    }

    # Menu name, winget ID, name shown in Windows "Installed apps"
    $apps = @(
        ,@("Google Chrome",   "Google.Chrome",                        "Google Chrome*")
        ,@("Mozilla Firefox", "Mozilla.Firefox",                      "Mozilla Firefox*")
        ,@("Discord",         "Discord.Discord",                      "Discord")
        ,@("Slack",           "SlackTechnologies.Slack",              "Slack*")
        ,@("Microsoft Teams", "Microsoft.Teams",                      "Microsoft Teams")
        ,@("Microsoft Office (365)", "Microsoft.Office",              "Microsoft 365 Apps*")
        ,@("VLC",             "VideoLAN.VLC",                         "VLC media player*")
        ,@("WinRAR",          "RARLab.WinRAR",                        "WinRAR*")
        ,@("PdfCraft",        "ArtCraft.PdfCraft",                    "PdfCraft*")
        ,@("Bitdefender",     "Bitdefender.Bitdefender",              "Bitdefender*")
        ,@("Tailscale",       "Tailscale.Tailscale",                  "Tailscale*")
        ,@("RustDesk",        "RustDesk.RustDesk",                    "RustDesk*")
        ,@("Free Cam (link only)", "",                                "")
    )

    for ($i = 0; $i -lt $apps.Count; $i++) { Write-Host ("{0,3}. {1}" -f ($i + 1), $apps[$i][0]) }
    $answer = Read-Host "Numbers to install (e.g. 1 3 6), 'a' for all, Enter to cancel"
    if ($answer.Trim() -eq "a") {
        $picks = 1..$apps.Count
    } else {
        $picks = $answer -split "[,\s]+" | Where-Object { $_ -match '^\d+$' } |
            ForEach-Object { [int]$_ } | Where-Object { $_ -ge 1 -and $_ -le $apps.Count } | Select-Object -Unique
    }
    if (-not $picks) { Write-Host "Nothing selected."; return }

    $uninstall = "Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
    $installed = (Get-ItemProperty "HKLM:\$uninstall", "HKCU:\$uninstall",
        "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue).DisplayName
    $failed = @()

    foreach ($n in $picks) {
        $name, $id, $match = $apps[$n - 1]
        if (-not $id) {
            Write-Host "Get Free Cam here (Ctrl+click): https://www.freescreenrecording.com/" -ForegroundColor Cyan
            continue
        }
        $found = $installed -like $match
        if ($id -eq "Microsoft.Teams" -and (Get-AppxPackage MSTeams)) { $found = $true }
        if ($id -eq "Microsoft.Office") {
            $found = $installed -match '^Microsoft (365( Apps.*)? - |Office (Standard|Professional|Home|LTSC|365))'
        }
        if (-not $found) {
            winget list --id $id -e --accept-source-agreements | Out-Null
            $found = $LASTEXITCODE -eq 0
        }
        if ($found) {
            Write-Host "$name is already installed, skipping." -ForegroundColor Yellow
            continue
        }
        Write-Host "Installing $name..." -ForegroundColor Cyan
        winget install --id $id -e --source winget --silent --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { $failed += $name }
    }

    if ($failed) { Write-Host "Failed: $($failed -join ', ')" -ForegroundColor Red }
    else { Write-Host "Done." -ForegroundColor Green }
}

Install-Apps
