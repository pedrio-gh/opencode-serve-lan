#!/bin/bash
# <xbar.title>OpenCode Serve</xbar.title>
# <xbar.desc>Controls the OpenCode web server (LAN access)</xbar.desc>
# <xbar.version>3.0</xbar.version>
# <xbar.author>pedrio</xbar.author>

SERVICE="com.opencode.serve-lan"
PLIST="$HOME/Library/LaunchAgents/$SERVICE.plist"
SELF="$0"
IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo "?.?.?.?")
URL="http://$IP:4096"

if launchctl list "$SERVICE" &>/dev/null; then
    RUNNING=true
else
    RUNNING=false
fi

# Generate QR code as base64 (if qrencode is available)
QR=""
if command -v qrencode &>/dev/null; then
    QR=$(qrencode -t PNG -s 6 -m 2 -o - "$URL" 2>/dev/null | base64)
fi

# Menu bar title
if $RUNNING; then
    echo ">_ | size=12 font=Menlo color=#00c853"
else
    echo ">_ | size=12 font=Menlo color=#888888"
fi

echo "---"

if $RUNNING; then
    echo "OpenCode Serve | color=green"
    echo "Status: Running | color=green"
    echo "$URL | href=$URL"
    echo "Copy URL | bash=/bin/bash param1=-c param2=\"echo $URL | pbcopy\" terminal=false"
    echo "---"
    if [ -n "$QR" ]; then
        echo "Scan to connect: | image=$QR"
    fi
    echo "---"
    echo "Stop | bash=/bin/bash param1=-c param2=\"launchctl unload $PLIST\" terminal=false refresh=true"
else
    echo "OpenCode Serve | color=red"
    echo "Status: Stopped | color=red"
    echo "---"
    echo "Start | bash=/bin/bash param1=-c param2=\"launchctl load $PLIST\" terminal=false refresh=true"
fi

echo "---"
echo "Uninstall | bash=/bin/bash param1=-c param2=\"launchctl unload $PLIST; rm -f $PLIST; rm -f '$SELF'\" terminal=false refresh=true"
