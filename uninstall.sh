#!/bin/bash
set -e

echo "=== OpenCode Serve LAN Uninstaller ==="
echo ""

SERVICE="com.opencode.serve-lan"
PLIST="$HOME/Library/LaunchAgents/$SERVICE.plist"
PLUGIN="$HOME/Library/Application Support/xbar/plugins/opencode-forward.10s.sh"
CLI="$HOME/.local/bin/opencode-forward"

# Stop and remove service
if [ -f "$PLIST" ]; then
    launchctl unload "$PLIST" 2>/dev/null || true
    rm -f "$PLIST"
    echo "Removed launchd service"
else
    echo "No launchd service found"
fi

# Remove xbar plugin
if [ -f "$PLUGIN" ]; then
    rm -f "$PLUGIN"
    echo "Removed xbar plugin"
else
    echo "No xbar plugin found"
fi

# Remove CLI
if [ -f "$CLI" ]; then
    rm -f "$CLI"
    echo "Removed CLI tool"
else
    echo "No CLI tool found"
fi

echo ""
echo "Done! Everything has been removed."
echo "Note: xbar and qrencode were not uninstalled (you may use them for other things)."
echo "To remove them: brew uninstall qrencode && brew uninstall --cask xbar"
