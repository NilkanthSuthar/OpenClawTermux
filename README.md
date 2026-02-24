# OpenClawTermux

AI-powered phone automation via Telegram using OpenClaw + Termux + ADB Wireless Debugging.

Control your Android phone remotely - open apps, search YouTube, control media, toggle settings, and more.

## Features

| Category | Capabilities |
|----------|-------------|
| **Apps** | Open, close, list apps, recent apps, split-screen |
| **Deep Links** | YouTube, Google, Maps, Spotify, WhatsApp, Telegram, Instagram, Twitter, Email |
| **Media** | Volume control, play/pause, next/prev track |
| **System** | WiFi, Bluetooth, Airplane mode, Brightness, DND, Rotation, Flashlight |
| **Screen** | Screenshot, tap, swipe, type, screen on/off/lock |
| **Info** | Battery, storage, memory, IP address, WiFi info |
| **Notifications** | Open/dismiss notifications, quick settings |
| **Visual AI** | Complex UI automation via Gemini Vision |

## Requirements

- Android phone (tested on Samsung S21 Ultra)
- [Termux](https://f-droid.org/en/packages/com.termux/) from F-Droid
- Wireless Debugging enabled (Developer Options)
- [Telegram Bot Token](https://t.me/BotFather)
- [Gemini API Key](https://aistudio.google.com/apikey)

## Quick Install

```bash
# 1. Update Termux
yes | pkg update && yes | pkg upgrade
pkg install -y nodejs git curl android-tools

# 2. Fix network interface (required for OpenClaw)
cat > /data/data/com.termux/files/usr/bin/ifconfig << 'EOF'
#!/data/data/com.termux/files/usr/bin/sh
echo "lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536"
echo "        inet 127.0.0.1  netmask 255.0.0.0"
EOF
chmod +x /data/data/com.termux/files/usr/bin/ifconfig

# 3. Install OpenClaw
npm install -g openclaw@2026.2.19
openclaw onboard

# 4. Set Gemini API key
openclaw auth add google --key "YOUR_GEMINI_API_KEY"

# 5. Clone this repo
git clone https://github.com/NilkanthSuthar/OpenClawTermux.git
cd OpenClawTermux

# 6. Deploy scripts
cp phone_control.sh ~/phone_control.sh
cp phone_agent.sh ~/phone_agent.sh
cp start_bot.sh ~/start_bot.sh
cp AGENTS.md ~/.openclaw/workspace/AGENTS.md
chmod +x ~/phone_control.sh ~/phone_agent.sh ~/start_bot.sh

# 7. Connect ADB (one-time)
# Go to Settings > Developer Options > Wireless Debugging
# Note the port number, then:
adb connect localhost:PORT

# 8. Start the bot
bash ~/start_bot.sh
```

## Usage

Send messages to your Telegram bot:

| You say | Phone does |
|---------|------------|
| "Open YouTube" | Opens YouTube app |
| "Search YouTube for lofi music" | Opens YouTube with search |
| "Turn on WiFi" | Enables WiFi |
| "What's my battery level?" | Reports battery % |
| "Navigate to nearest coffee shop" | Opens Maps navigation |
| "Play music" | Plays/resumes media |
| "Volume up" | Increases volume |
| "Open Settings and enable Dark Mode" | Visual AI navigates UI |

## Files

| File | Purpose |
|------|---------|
| `phone_control.sh` | 55+ commands for phone control |
| `phone_agent.sh` | Visual AI agent (screenshot → Gemini → actions) |
| `start_bot.sh` | Startup script with ADB auto-connect |
| `connect.sh` | ADB pairing helper |
| `install.sh` | One-command installer |
| `AGENTS.md` | AI instructions (copy to OpenClaw workspace) |

## Commands Reference

### Apps
```bash
bash ~/phone_control.sh open-app com.google.android.youtube
bash ~/phone_control.sh kill-app com.whatsapp
bash ~/phone_control.sh list-apps
bash ~/phone_control.sh recents
```

### Deep Links
```bash
bash ~/phone_control.sh youtube-search "lofi music"
bash ~/phone_control.sh google-search "weather today"
bash ~/phone_control.sh maps-navigate "Times Square NYC"
bash ~/phone_control.sh spotify-search "chill vibes"
bash ~/phone_control.sh whatsapp-send 1234567890 "Hello!"
bash ~/phone_control.sh telegram-open username
bash ~/phone_control.sh open-url "https://github.com"
```

### Media
```bash
bash ~/phone_control.sh volume-up
bash ~/phone_control.sh volume-down
bash ~/phone_control.sh media-play
bash ~/phone_control.sh media-pause
bash ~/phone_control.sh media-next
```

### System
```bash
bash ~/phone_control.sh wifi on|off
bash ~/phone_control.sh bluetooth on|off
bash ~/phone_control.sh brightness 255
bash ~/phone_control.sh dnd on|off
bash ~/phone_control.sh rotation auto|off
```

### Info
```bash
bash ~/phone_control.sh battery
bash ~/phone_control.sh storage
bash ~/phone_control.sh memory
bash ~/phone_control.sh ip-address
```

### Screen
```bash
bash ~/phone_control.sh screenshot
bash ~/phone_control.sh tap 540 1200
bash ~/phone_control.sh swipe 540 1500 540 500
bash ~/phone_control.sh home
bash ~/phone_control.sh back
```

### Visual AI Agent
```bash
bash ~/phone_agent.sh "Open Settings and enable Dark Mode"
bash ~/phone_agent.sh "Open Instagram and like the first post"
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "ADB not connected" | `adb connect localhost:PORT` (get PORT from Wireless Debugging) |
| Apps don't open | Run `bash ~/phone_control.sh test-connection` |
| Visual agent fails | Ensure Wireless Debugging is enabled |
| Bot not responding | Restart with `bash ~/start_bot.sh` |

## License

MIT
