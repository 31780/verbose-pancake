#!/bin/bash
#
# Installation script for Samsung 940XFG speaker fix
#

set -e

echo "========================================="
echo "Samsung 940XFG Speaker Fix Installer"
echo "========================================="
echo ""

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
USERNAME="$(whoami)"
HOME_DIR="$HOME"

echo "📋 Installation details:"
echo "  User: $USERNAME"
echo "  Home: $HOME_DIR"
echo "  Script location: $SCRIPT_DIR"
echo ""

# Check if hda-verb is installed
if ! command -v hda-verb &> /dev/null; then
    echo "❌ Error: hda-verb is not installed"
    echo "   Please install it first: sudo apt install alsa-tools"
    exit 1
fi

# Create scripts directory if it doesn't exist
echo "📦 Setting up scripts directory..."
mkdir -p "$HOME_DIR/scripts"

# Copy the initialization script
echo "📦 Installing speaker initialization script..."
cp "$SCRIPT_DIR/scripts/samsung-940xfg-speaker-init.sh" "$HOME_DIR/scripts/"
chmod +x "$HOME_DIR/scripts/samsung-940xfg-speaker-init.sh"

# Create user systemd directory if it doesn't exist
echo "📦 Setting up systemd services..."
mkdir -p "$HOME_DIR/.config/systemd/user"

# Install user service (boot)
echo "📦 Installing boot service..."
sed "s|YOUR_USERNAME|$USERNAME|g" "$SCRIPT_DIR/systemd/samsung-speaker-init.service" > "$HOME_DIR/.config/systemd/user/samsung-speaker-init.service"
systemctl --user daemon-reload
systemctl --user enable samsung-speaker-init.service
systemctl --user start samsung-speaker-init.service

# Install system service (resume)
echo "📦 Installing suspend/resume service..."
sudo sed "s|YOUR_USERNAME|$USERNAME|g" "$SCRIPT_DIR/systemd/samsung-speaker-resume.service" | sudo tee /etc/systemd/system/samsung-speaker-resume.service > /dev/null
sudo systemctl daemon-reload
sudo systemctl enable samsung-speaker-resume.service

# Configure sudo to allow running the script without password (optional but recommended)
echo ""
echo "📋 Sudo Configuration:"
echo "For seamless operation, the speaker init script needs to run with root privileges."
echo "You can either:"
echo "  1. Enter your password each time at boot"
echo "  2. Allow passwordless sudo for this specific script (recommended)"
echo ""
read -p "Configure passwordless sudo for the speaker script? [y/N] " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "$USERNAME ALL=(ALL) NOPASSWD: $HOME_DIR/scripts/samsung-940xfg-speaker-init.sh" | sudo tee "/etc/sudoers.d/samsung-speaker-fix" > /dev/null
    sudo chmod 0440 "/etc/sudoers.d/samsung-speaker-fix"
    echo "✅ Passwordless sudo configured"
fi

echo ""
echo "========================================="
echo "✅ Installation Complete!"
echo "========================================="
echo ""
echo "Your speakers will now:"
echo "  • Work automatically at every boot"
echo "  • Re-initialize after suspend/resume"
echo ""
echo "Commands:"
echo "  • Check boot service:   systemctl --user status samsung-speaker-init.service"
echo "  • Check resume service: sudo systemctl status samsung-speaker-resume.service"
echo "  • Manual run:           sudo $HOME_DIR/scripts/samsung-940xfg-speaker-init.sh"
echo "  • Disable boot service: systemctl --user disable samsung-speaker-init.service"
echo "  • Disable resume:       sudo systemctl disable samsung-speaker-resume.service"
echo ""
