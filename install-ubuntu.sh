#!/usr/bin/env bash
# Interactive app installer for Ubuntu (64-bit Intel/AMD).

failed=()
try() { "$@" </dev/null || failed+=("$*"); }

# True if the app is already there as a command, snap or deb package
have() {
    command -v "$1" >/dev/null || snap list "$1" >/dev/null 2>&1 ||
        dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'ok installed'
}
skip() { echo "$1 is already installed, skipping."; }
apt_app() { if have "$1" || have "${2:-$1}"; then skip "$1"; else try sudo apt-get install -y "$1"; fi; }
snap_app() { if have "$1"; then skip "$1"; else try sudo snap install "$1"; fi; }

chrome() {
    have google-chrome && { skip "Google Chrome"; return; }
    try wget -qO /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
    try sudo apt-get install -y /tmp/chrome.deb
}
discord_app() {
    have discord && { skip Discord; return; }
    if wget -qO /tmp/discord.deb "https://discord.com/api/download?platform=linux&format=deb"; then
        try sudo apt-get install -y /tmp/discord.deb
    else
        failed+=("Discord download")
    fi
}
obs_app() {
    have obs && { skip "OBS Studio"; return; }
    try sudo add-apt-repository -y ppa:obsproject/obs-studio
    try sudo apt-get update
    try sudo apt-get install -y obs-studio
}
archive() {
    try sudo add-apt-repository -y multiverse
    apt_app rar
    apt_app unrar
}
tailscale_app() {
    have tailscale && { skip Tailscale; return; }
    have curl || try sudo apt-get install -y curl
    try bash -o pipefail -c 'curl -fsSL https://tailscale.com/install.sh | sh'
}
rustdesk_app() {
    have rustdesk && { skip RustDesk; return; }
    local url
    url=$(wget -qO- https://api.github.com/repos/rustdesk/rustdesk/releases/latest |
        grep -o 'https://[^"]*-x86_64\.deb' | head -n 1)
    if [ -n "$url" ] && wget -qO /tmp/rustdesk.deb "$url"; then
        try sudo apt-get install -y /tmp/rustdesk.deb
    else
        failed+=("RustDesk download")
    fi
}

main() {
    local names=("Google Chrome" "Mozilla Firefox" "Discord" "Slack" "Teams (web link only)"
        "LibreOffice" "VLC" "RAR tools" "OBS Studio" "Tailscale" "RustDesk" "PdfCraft (link only)")
    local actions=("chrome" "snap_app firefox" "discord_app" "snap_app slack" "echo Teams: https://teams.microsoft.com"
        "apt_app libreoffice" "apt_app vlc" "archive" "obs_app" "tailscale_app" "rustdesk_app"
        "echo PdfCraft: https://getartcraft.com/apps/pdfcraft")
    local i n answer picks

    for i in "${!names[@]}"; do printf '%3d. %s\n' $((i + 1)) "${names[$i]}"; done
    # Read from the keyboard, because stdin is the script itself when piped to bash
    read -rp "Numbers to install (e.g. 1 3 6), 'a' for all, Enter to cancel: " answer </dev/tty
    [ "$answer" = a ] && answer=$(seq -s ' ' ${#names[@]})
    read -ra picks <<<"${answer//,/ }"
    [ ${#picks[@]} -eq 0 ] && { echo "Nothing selected."; return; }

    try sudo apt-get update
    for n in "${picks[@]}"; do
        if [[ $n =~ ^[1-9][0-9]?$ ]] && ((n <= ${#names[@]})); then
            ${actions[n - 1]}
        else
            echo "Ignoring '$n'"
        fi
    done

    if [ ${#failed[@]} -gt 0 ]; then
        printf 'Failed: %s\n' "${failed[@]}"
        return 1
    fi
    echo "Done."
}

main
