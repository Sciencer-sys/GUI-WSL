# One-Click WSL GUI Installer (PowerShell)

# Stop on errors
$ErrorActionPreference = "Stop"

# 1. Check if WSL is installed
if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) {
    Write-Host "WSL is not installed. Please install WSL and a Linux distro first." -ForegroundColor Red
    exit 1
}

# 2. Define WSL Bash script path and contents
$bashScriptPath = "/tmp/setup_wsl_xfce_rdp.sh"
$bashScriptContent = @"
#!/usr/bin/env bash
set -euo pipefail

# Windows Desktop path
WIN_USER=\$(cmd.exe /C "echo %USERNAME%" | tr -d '\r')
DESKTOP_PATH="/mnt/c/Users/\$WIN_USER/Desktop"
RDP_SHORTCUT="\$DESKTOP_PATH/WSL_XFCE_RDP.bat"

# Update & upgrade
sudo apt update && sudo apt full-upgrade -y

# Install XFCE, XRDP, utilities
sudo apt install -y xfce4 xfce4-goodies dbus-x11 x11-xserver-utils xrdp

# Backup XRDP config
XRDP_CONF="/etc/xrdp/xrdp.ini"
sudo cp -v "\$XRDP_CONF" "\${XRDP_CONF}.bak"

# Bind XRDP to localhost
sudo sed -i '/^\[globals\]/,/^\[/{s/^port=.*/port=3389/}' "\$XRDP_CONF"
sudo sed -i '/^\[globals\]/,/^\[/{s/^address=.*/address=127.0.0.1/}' "\$XRDP_CONF"

# Set XFCE as default session
echo "xfce4-session" > ~/.xsession

# Enable and start XRDP
if command -v systemctl >/dev/null 2>&1; then
    sudo systemctl enable xrdp --now
else
    sudo service xrdp start || sudo /etc/init.d/xrdp start || (sudo /usr/sbin/xrdp-sesman & sudo /usr/sbin/xrdp &)
fi

# Create Windows RDP shortcut
printf '%s\r\n' '@echo off' 'mstsc /v:127.0.0.1:3389' | tee "\$RDP_SHORTCUT" >/dev/null

echo "WSL GUI setup complete! Use the shortcut on your Desktop to start."
"@

# 3. Write the Bash script into WSL
wsl -- bash -c "echo \"$bashScriptContent\" > $bashScriptPath && chmod +x $bashScriptPath"

# 4. Execute the Bash script in WSL
Write-Host "Running WSL GUI setup..." -ForegroundColor Cyan
wsl -- bash -c "sudo $bashScriptPath"

Write-Host "`nAll done! Check your Windows Desktop for the 'WSL_XFCE_RDP.bat' shortcut." -ForegroundColor Green
Write-Host "Double-click it to launch your WSL GUI via RDP."
