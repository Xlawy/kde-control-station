#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if command -v msgfmt >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
    echo "==> Building translations..."
    bash ./build --i18n-only || true
fi

echo "==> Installing / upgrading KdeControlStation plasmoid..."
if kpackagetool6 --type Plasma/Applet --list | grep -q "^KdeControlStation$"; then
    kpackagetool6 --type Plasma/Applet --upgrade package
else
    kpackagetool6 --type Plasma/Applet --install package
fi

echo "==> Done! Restarting Plasma Shell to apply changes..."
systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
echo "==> All set. Note: AirPods card requires kAirPods (kairpodsd) to be installed and running."
