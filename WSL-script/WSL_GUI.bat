#!/bin/bash
# ===============================
# Kali WSL + XRDP + Windows Shortcut Setup
# ===============================

# Exit on any error
set -e

# ====== Variables ======
WIN_USER=$(cmd.exe /C "echo %USERNAME%" | tr -d '\r')
DESKTOP_PATH="/mnt/c/Users/$WIN_USER/Desktop"
RDP_SHORTCUT="$DESKTOP_PATH/Kali_WSL_RDP.bat"

echo "Updating Kali repositories..."
sudo apt update && sudo apt upgrade -y

echo "Installing XFCE desktop environment..."
sudo apt install -y xfce4 xfce4-goodies dbus-x11 x11-xserver-utils

echo "Installing XRDP..."
sudo apt install -y xrdp

echo "Installing common Kali tools..."
sudo apt install -y kali-linux-default

echo "Configuring XRDP to bind only to localhost..."
XRDP_CONF="/etc/xrdp/xrdp.ini"
sudo sed -i 's|^port=.*|port=tcp://127.0.0.1:3389|' "$XRDP_CONF"
# Comment out any other port lines
sudo sed -i '/^#.*port=/!s/^port=/# port=/' "$XRDP_CONF"

echo "Setting XFCE as the default session..."
echo "xfce4-session" > ~/.xsession

echo "Enabling and starting XRDP service..."
sudo systemctl enable xrdp --now
sudo systemctl restart xrdp

# ====== Create Windows RDP Shortcut ======
echo "Creating Windows RDP shortcut on Desktop..."
cat <<EOF > "$RDP_SHORTCUT"
@echo off
REM RDP Shortcut to WSL Kali
mstsc /v:127.0.0.1:3389
EOF

echo "Making shortcut executable..."
chmod +x "$RDP_SHORTCUT"

echo "Setup complete!"
echo "Your XRDP server is running on 127.0.0.1:3389."
echo "A Windows desktop shortcut 'Kali_WSL_RDP' has been created for one-click access."
