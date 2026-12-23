# App installer

Scripts that install my usual programs on Windows (PowerShell, using winget) and Ubuntu (Bash, using vendor packages, apt and snap). Each script shows a numbered menu so you can choose what to install. Apps that are already installed are skipped.

## What it installs

| App | Windows | Ubuntu |
| --- | --- | --- |
| Google Chrome | Yes | Yes |
| Mozilla Firefox | Yes | Yes |
| Slack | Yes | Yes |
| Microsoft Teams | Yes | Web version: https://teams.microsoft.com |
| Office suite | Microsoft 365 apps (licence needed) | LibreOffice |
| VLC | Yes | Yes |
| Archive tool | WinRAR (paid after the trial) | `rar` and `unrar` |
| PdfCraft | Yes | Manual: https://getartcraft.com/apps/pdfcraft |
| Bitdefender | Yes | No |
| Screen recorder | Free Cam, manual: https://www.freescreenrecording.com/ | OBS Studio |
| Tailscale | Yes | Yes |
| RustDesk | Yes | Yes |

## Run it

### Windows

Open PowerShell as administrator (to avoid repeated prompts) and run:

```powershell
irm https://raw.githubusercontent.com/SoulRe/Company/main/onboarding-install.ps1 | iex
```

### Ubuntu

Open a terminal and run (it asks for your `sudo` password when needed):

```bash
wget -qO- https://raw.githubusercontent.com/SoulRe/Company/main/install-ubuntu.sh | bash
```

## Get device details

Saves the model, CPU, RAM, storage, and serial number / MAC to `asset_HOSTNAME.txt` on the Desktop, with the hostname on the first line.

### Windows

```powershell
irm https://raw.githubusercontent.com/SoulRe/Company/main/specs.ps1 | iex
```

### Ubuntu

It asks for your `sudo` password to read the RAM and serial number.

```bash
wget -qO- https://raw.githubusercontent.com/SoulRe/Company/main/specs.sh | bash
```

## After installing

- **Tailscale:** sign in from the tray icon on Windows, or run `sudo tailscale up` on Ubuntu.
- **RustDesk:** set a strong, unique password on each machine if you need unattended access.

## Requirements

- Windows 10 or 11 with winget (App Installer), or 64-bit Intel/AMD Ubuntu
- An internet connection

## Note

These commands run whatever is currently in the scripts, so read them first. Running them accepts package license agreements on your behalf.
