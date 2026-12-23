# App installer

A PowerShell script that installs my usual programs on a Windows PC using winget. Apps that are already installed are skipped.

## What it installs

- Google Chrome
- Mozilla Firefox
- Discord
- Slack
- Microsoft Teams
- VLC
- WinRAR (paid after the trial)
- PdfCraft
- Bitdefender

Free Cam isn't installed automatically. The script prints its link at the end: https://www.freescreenrecording.com/

## Run it

Open PowerShell/Bash Terminal (as administrator, to avoid repeated prompts) and run:

```powershell
irm https://raw.githubusercontent.com/SoulRe/Company/main/onboarding-install.ps1 | iex
```
```Bash
wget -qO- https://raw.githubusercontent.com/SoulRe/Company/main/install-ubuntu.sh | bash
```

## Requirements

- Windows 10 or 11 with winget (App Installer)
- An internet connection

## Note

This command runs whatever is currently in the script, so read it first. Running it accepts the package and source license agreements on your behalf.
