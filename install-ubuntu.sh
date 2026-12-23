#!/usr/bin/env bash
# Personal app installer for Ubuntu (64-bit Intel/AMD).

main() {
    failed=()
    try() { echo "==> $*"; "$@" </dev/null || failed+=("$*"); }

    try sudo apt-get update
    try sudo add-apt-repository -y multiverse
    for pkg in vlc rar unrar obs-studio; do
        try sudo apt-get install -y "$pkg"
    done

    # Google Chrome, from Google's official package
    if ! command -v google-chrome >/dev/null; then
        deb=/tmp/chrome.deb
        try wget -qO "$deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
        try sudo apt-get install -y "$deb"
    fi

    # teams-for-linux is an unofficial Teams client
    for app in firefox discord slack teams-for-linux; do
        snap list "$app" >/dev/null 2>&1 || try sudo snap install "$app"
    done

    echo "PdfCraft, install manually: https://getartcraft.com/apps/pdfcraft"

    if [ ${#failed[@]} -gt 0 ]; then
        printf 'Failed: %s\n' "${failed[@]}"
        return 1
    fi
    echo "All done."
}

main
