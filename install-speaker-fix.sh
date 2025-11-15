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

# Install system services (both boot and resume run as root)
echo "📦 Installing system services..."

# Install boot service
echo "📦 Installing boot service..."
sudo sed "s|YOUR_USERNAME|$USERNAME|g" "$SCRIPT_DIR/systemd/samsung-speaker-init.service" | sudo tee /etc/systemd/system/samsung-speaker-init.service > /dev/null

# Install suspend/resume service
echo "📦 Installing suspend/resume service..."
sudo sed "s|YOUR_USERNAME|$USERNAME|g" "$SCRIPT_DIR/systemd/samsung-speaker-resume.service" | sudo tee /etc/systemd/system/samsung-speaker-resume.service > /dev/null

# Enable and start services
sudo systemctl daemon-reload
sudo systemctl enable samsung-speaker-init.service
sudo systemctl start samsung-speaker-init.service
sudo systemctl enable samsung-speaker-resume.service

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
echo "  • Check boot service:   sudo systemctl status samsung-speaker-init.service"
echo "  • Check resume service: sudo systemctl status samsung-speaker-resume.service"
echo "  • Manual run:           sudo $HOME_DIR/scripts/samsung-940xfg-speaker-init.sh"
echo "  • Disable boot service: sudo systemctl disable samsung-speaker-init.service"
echo "  • Disable resume:       sudo systemctl disable samsung-speaker-resume.service"
echo ""
