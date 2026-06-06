#!/bin/bash
# Installs fingerprint lock screen support for COSMIC on Surface Go
# Requires: swaylock, fprintd, systemd

set -e

if [ "$EUID" -ne 0 ] && ! sudo -n true 2>/dev/null; then
    echo "This script requires sudo for system file installation."
fi

echo "Installing PAM config for swaylock..."
sudo cp etc/pam.d/swaylock /etc/pam.d/swaylock

echo "Installing lock handler script..."
sudo cp usr/local/bin/cosmic-lock-handler /usr/local/bin/cosmic-lock-handler
sudo chmod +x /usr/local/bin/cosmic-lock-handler

echo "Installing systemd user service..."
mkdir -p ~/.config/systemd/user
cp .config/systemd/user/cosmic-lock-handler.service ~/.config/systemd/user/

echo "Enabling service..."
systemctl --user daemon-reload
systemctl --user enable --now cosmic-lock-handler.service

echo ""
echo "Done. Enrol your fingerprint if you haven't already:"
echo "  fprintd-enroll -f right-index-finger"
