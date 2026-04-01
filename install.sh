#!/bin/bash
# Multi-State Launcher Installation Script

set -e

# Configuration
SCRIPT_NAME="msl"
INSTALL_DIR="${1:-.}"
CONFIG_DIR="$HOME/.config/msl"
LOCAL_CONFIG="$INSTALL_DIR/.config/msl/config"

echo "Installing Multi-State Launcher..."

# Ensure install directory exists
if [ ! -d "$INSTALL_DIR" ]; then
    echo "Error: Installation directory not found: $INSTALL_DIR" >&2
    exit 1
fi

# Ensure lib directory exists
if [ ! -d "$INSTALL_DIR/lib" ]; then
    echo "Error: Library directory not found: $INSTALL_DIR/lib" >&2
    exit 1
fi

# Make main script executable
if [ -f "$INSTALL_DIR/$SCRIPT_NAME" ]; then
    chmod +x "$INSTALL_DIR/$SCRIPT_NAME"
    echo "✓ Made $SCRIPT_NAME executable"
else
    echo "Error: Script not found: $INSTALL_DIR/$SCRIPT_NAME" >&2
    exit 1
fi

# Create config directory
mkdir -p "$CONFIG_DIR"
echo "✓ Created config directory: $CONFIG_DIR"

# Copy config if not already present
if [ ! -f "$CONFIG_DIR/config" ]; then
    if [ -f "$LOCAL_CONFIG" ]; then
        cp "$LOCAL_CONFIG" "$CONFIG_DIR/config"
        echo "✓ Installed default config to $CONFIG_DIR/config"
    else
        echo "⚠ No config file found. Edit ~/.config/msl/config manually or copy from examples/"
    fi
else
    echo "ℹ Config file already exists at $CONFIG_DIR/config (not overwriting)"
fi

echo ""
echo "Installation complete!"
echo ""
echo "Next steps:"
echo "1. Edit your config file:"
echo "   nano $CONFIG_DIR/config"
echo ""
echo "2. Test the script:"
echo "   $INSTALL_DIR/$SCRIPT_NAME"
echo ""
echo "3. Bind to a key in your window manager:"
echo "   bindsym XF86AudioPlay $INSTALL_DIR/$SCRIPT_NAME"
