#!/data/data/com.termux/files/usr/bin/bash
# OpenClawTermux Installer

echo ""
echo "🤖 OpenClawTermux Installer"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Step 1
echo "📦 Step 1/6: Updating packages..."
yes | pkg update
yes | pkg upgrade
echo "✅ Done"

# Step 2
echo ""
echo "📦 Step 2/6: Installing dependencies..."
pkg install -y nodejs git curl android-tools
echo "✅ Done"

# Step 3
echo ""
echo "🔧 Step 3/6: Fixing network interface..."
cat > /data/data/com.termux/files/usr/bin/ifconfig << 'EOF'
#!/data/data/com.termux/files/usr/bin/sh
echo "lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536"
echo "        inet 127.0.0.1  netmask 255.0.0.0"
EOF
chmod +x /data/data/com.termux/files/usr/bin/ifconfig
echo "✅ Done"

# Step 4
echo ""
echo "📦 Step 4/6: Installing OpenClaw..."
npm install -g openclaw@2026.2.19
echo "✅ Done"

# Step 5
echo ""
echo "📥 Step 5/6: Downloading scripts..."
REPO="https://raw.githubusercontent.com/NilkanthSuthar/OpenClawTermux/main"
curl -sL "$REPO/phone_control.sh" > ~/phone_control.sh && chmod +x ~/phone_control.sh
curl -sL "$REPO/phone_agent.sh" > ~/phone_agent.sh && chmod +x ~/phone_agent.sh
curl -sL "$REPO/start_bot.sh" > ~/start_bot.sh && chmod +x ~/start_bot.sh
mkdir -p ~/.openclaw/workspace
curl -sL "$REPO/AGENTS.md" > ~/.openclaw/workspace/AGENTS.md
echo "✅ Done"

# Step 6
echo ""
echo "🔧 Step 6/6: Running OpenClaw onboard..."
openclaw onboard
echo "✅ Done"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 INSTALLATION COMPLETE!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Next steps:"
echo "  1. openclaw auth add google --key YOUR_GEMINI_API_KEY"
echo "  2. Enable Wireless Debugging in Developer Options"
echo "  3. adb connect localhost:PORT"
echo "  4. bash ~/start_bot.sh"
echo ""
