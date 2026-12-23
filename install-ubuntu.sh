#!/usr/bin/env bash
# Personal app installer for Ubuntu (64-bit Intel/AMD).

main() {
    failed=()
    try() { echo "==> $*"; "$@" </dev/null || failed+=("$*"); }

    # True if the app is already there as a command, snap or deb package
    have() {
        command -v "$1" >/dev/null || snap list "$1" >/dev/null 2>&1 ||
            dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'ok installed'
    }

    try sudo apt-get update
    try sudo add-apt-repository -y multiverse
    for pkg in vlc rar unrar obs-studio; do
        name=$pkg
        [ "$pkg" = obs-studio ] && name=obs
        if have "$pkg" || have "$name"; then
            echo "$pkg is already installed, skipping."
        else
            try sudo apt-get install -y "$pkg"
        fi
    done

    # Google Chrome, from Google's official package
    if ! command -v google-chrome >/dev/null; then
        deb=/tmp/chrome.deb
        try wget -qO "$deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
        try sudo apt-get install -y "$deb"
    fi

    # teams-for-linux is an unofficial Teams client
    for app in firefox discord slack teams-for-linux; do
        have "$app" || try sudo snap install "$app"
    done

    # Tailscale, using its official install script
    if ! command -v tailscale >/dev/null; then
        try bash -o pipefail -c 'wget -qO- https://tailscale.com/install.sh | sh'
    fi

    # RustDesk, latest .deb from its GitHub releases
    if ! command -v rustdesk >/dev/null; then
        url=$(wget -qO- https://api.github.com/repos/rustdesk/rustdesk/releases/latest |
            grep -o 'https://[^"]*-x86_64\.deb' | head -n 1)
        if [ -n "$url" ] && wget -qO /tmp/rustdesk.deb "$url"; then
            try sudo apt-get install -y /tmp/rustdesk.deb
        else
            failed+=("RustDesk download")
        fi
    fi

    echo "PdfCraft, install manually: https://getartcraft.com/apps/pdfcraft"

    if [ ${#failed[@]} -gt 0 ]; then
        printf 'Failed: %s\n' "${failed[@]}"
        return 1
    fi
    echo "All done."
}

main
