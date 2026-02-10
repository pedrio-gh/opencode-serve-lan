#!/bin/bash
set -e

echo "=== OpenCode Serve LAN Installer ==="
echo ""

# Check macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo "Error: This only works on macOS."
    exit 1
fi

# Check opencode
OPENCODE=$(which opencode 2>/dev/null || echo "")
if [ -z "$OPENCODE" ]; then
    # Check common install location
    if [ -x "$HOME/.opencode/bin/opencode" ]; then
        OPENCODE="$HOME/.opencode/bin/opencode"
    else
        echo "Error: opencode not found. Install it first: https://opencode.ai"
        exit 1
    fi
fi
echo "Found opencode: $OPENCODE"

# Check/install brew dependencies
if ! command -v brew &>/dev/null; then
    echo "Error: Homebrew is required. Install it: https://brew.sh"
    exit 1
fi

if ! command -v qrencode &>/dev/null; then
    echo "Installing qrencode..."
    brew install qrencode
fi

# Install xbar if not present
if [ ! -d "/Applications/xbar.app" ]; then
    echo "Installing xbar..."
    brew install --cask xbar
fi

# Determine port (default 4096)
PORT="${1:-4096}"
echo "Using port: $PORT"

# Create launchd service
SERVICE="com.opencode.serve-lan"
PLIST="$HOME/Library/LaunchAgents/$SERVICE.plist"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$SERVICE</string>
    <key>ProgramArguments</key>
    <array>
        <string>$OPENCODE</string>
        <string>serve</string>
        <string>--hostname</string>
        <string>0.0.0.0</string>
        <string>--port</string>
        <string>$PORT</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/opencode-serve-lan.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/opencode-serve-lan.log</string>
</dict>
</plist>
EOF
echo "Created launchd service"

# Install CLI tool
mkdir -p "$HOME/.local/bin"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cp "$SCRIPT_DIR/opencode-forward" "$HOME/.local/bin/opencode-forward"
chmod +x "$HOME/.local/bin/opencode-forward"
echo "Installed CLI: opencode-forward"

# Check if ~/.local/bin is in PATH
if ! echo "$PATH" | tr ':' '\n' | grep -q "$HOME/.local/bin"; then
    echo ""
    echo "Warning: ~/.local/bin is not in your PATH."
    echo "Add this to your shell profile (~/.zshrc or ~/.bashrc):"
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi

# Install xbar plugin
XBAR_PLUGINS="$HOME/Library/Application Support/xbar/plugins"
mkdir -p "$XBAR_PLUGINS"

# Update port in plugin if non-default
sed "s|:4096|:$PORT|g" "$SCRIPT_DIR/opencode-forward.10s.sh" > "$XBAR_PLUGINS/opencode-forward.10s.sh"
chmod +x "$XBAR_PLUGINS/opencode-forward.10s.sh"
echo "Installed xbar plugin"

# Start the service
launchctl load "$PLIST" 2>/dev/null
echo ""

# Show result
IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "?.?.?.?")
echo "=== Done! ==="
echo ""
echo "OpenCode is now serving on your LAN:"
echo "  http://$IP:$PORT"
echo ""
echo "Menu bar: Look for the >_ icon (start xbar if not running)"
echo "CLI:      opencode-forward {start|stop|status|logs|uninstall}"
echo ""

# Launch xbar
open -a xbar 2>/dev/null
