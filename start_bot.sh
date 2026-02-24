#!/data/data/com.termux/files/usr/bin/bash
# ============================================
# OpenClaw Bot Startup Script
# Ensures ADB is connected before starting the gateway
# ============================================

echo "🤖 OpenClaw Bot Startup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check if ADB is installed
if ! command -v adb &>/dev/null; then
    echo "❌ ADB not found. Installing..."
    pkg install -y android-tools
fi

# Check for saved ADB config
ADB_CONFIG="$HOME/.openclaw_adb_config"

if [ -f "$ADB_CONFIG" ]; then
    ADB_ADDR=$(cat "$ADB_CONFIG")
    echo "📡 Connecting to saved ADB address: $ADB_ADDR"
    adb connect "$ADB_ADDR" >/dev/null 2>&1
    sleep 1
fi

# Verify connection
if adb get-state 1>/dev/null 2>&1; then
    echo "✅ ADB connected!"
    adb devices
else
    echo "⚠️  ADB not connected."
    echo ""
    echo "Please connect ADB manually:"
    echo "1. Go to Settings > Developer Options > Wireless Debugging"
    echo "2. Note the IP:PORT (e.g., localhost:37847)"
    echo "3. Run: adb connect localhost:PORT"
    echo "4. Then run this script again"
    echo ""
    read -p "Enter ADB address (IP:PORT) or press Enter to skip: " USER_ADDR
    
    if [ -n "$USER_ADDR" ]; then
        echo "Connecting to $USER_ADDR..."
        adb connect "$USER_ADDR"
        sleep 1
        if adb get-state 1>/dev/null 2>&1; then
            echo "$USER_ADDR" > "$ADB_CONFIG"
            echo "✅ Connected and saved!"
        else
            echo "❌ Connection failed. Starting bot anyway..."
        fi
    fi
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🚀 Starting OpenClaw Gateway..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Start the gateway
openclaw gateway --verbose
