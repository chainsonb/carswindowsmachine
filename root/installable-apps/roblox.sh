#!/usr/bin/env bash
set -Eeuo pipefail

APP_ID="org.vinegarhq.Sober"
FLATHUB_REPO="https://dl.flathub.org/repo/flathub.flatpakrepo"
LAUNCHER="/usr/local/bin/roblox-sober"

# Runtime: install and launch Sober as the desktop user.
if [[ "${1:-}" == "--run" ]]; then
    if [[ "${EUID}" -eq 0 ]]; then
        echo "Open Roblox as the desktop user, not root." >&2
        exit 1
    fi

    if ! command -v flatpak >/dev/null 2>&1; then
        echo "Flatpak is missing from the image." >&2
        exit 1
    fi

    LOG_DIR="${XDG_CACHE_HOME:-"$HOME/.cache"}"
    LOG_FILE="$LOG_DIR/roblox-sober.log"
    mkdir -p "$LOG_DIR"

    {
        flatpak remote-add --user --if-not-exists flathub "$FLATHUB_REPO"

        if ! flatpak info --user "$APP_ID" >/dev/null 2>&1; then
            flatpak install --user --assumeyes flathub "$APP_ID"
        fi
    } >>"$LOG_FILE" 2>&1 || {
        echo "Sober setup failed. See $LOG_FILE" >&2
        exit 1
    }

    exec flatpak run --user "$APP_ID" >>"$LOG_FILE" 2>&1
fi

# Image setup: install Flatpak and create a desktop launcher.
if [[ "${EUID}" -ne 0 ]]; then
    echo "Run image setup as root, or use --run from the desktop user." >&2
    exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
    echo "This setup script expects an Ubuntu/Debian image with apt-get." >&2
    exit 1
fi

if ! command -v flatpak >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y --no-install-recommends flatpak
    rm -rf /var/lib/apt/lists/*
fi

install -m 0755 "$0" "$LAUNCHER"

mkdir -p /usr/share/applications
cat > /usr/share/applications/roblox-sober.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Roblox (Sober)
Comment=Install and launch Roblox using Sober
Exec=/usr/local/bin/roblox-sober --run
Terminal=false
Categories=Game;
EOF

echo "Roblox launcher created. Sober will install for the desktop user on first launch."
