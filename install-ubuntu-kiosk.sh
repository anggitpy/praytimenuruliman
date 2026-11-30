#!/usr/bin/env bash
# Install the PrayTime signage launcher into the current user's GNOME autostart.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
AUTOSTART_DIR="${HOME}/.config/autostart"

mkdir -p "$AUTOSTART_DIR"
cat > "$AUTOSTART_DIR/praytime-signage.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=PrayTime Signage
Comment=Launch offline 3D prayer-time signage in kiosk mode
Exec=${REPO_DIR}/start.sh
Terminal=false
X-GNOME-Autostart-enabled=true
X-GNOME-Autostart-Delay=5
Categories=Utility;
EOF

chmod +x "${REPO_DIR}/start.sh"

# Keep the station awake while signage is displayed.
gsettings set org.gnome.desktop.session idle-delay 0 || true
gsettings set org.gnome.desktop.screensaver lock-enabled false || true
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' || true

echo "Autostart installed: ${AUTOSTART_DIR}/praytime-signage.desktop"
echo "Test now with: ${REPO_DIR}/start.sh"
echo "For unattended reboot, enable GDM auto-login once with:"
echo "  sudo ${REPO_DIR}/enable-autologin.sh"
