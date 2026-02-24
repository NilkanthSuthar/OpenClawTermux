#!/data/data/com.termux/files/usr/bin/bash
# ============================================
# OpenClaw Phone Control Script (ADB Auto-Reconnect)
# Run via: bash phone_control.sh <command> [args]
# ============================================

CMD="$1"
shift

# ADB Connection Config (will auto-detect or use saved)
ADB_CONFIG="$HOME/.openclaw_adb_config"

# Auto-detect and reconnect ADB if needed
ensure_adb_connected() {
  # Check if ADB is already connected
  if adb get-state 1>/dev/null 2>&1; then
    return 0
  fi

  # Try to reconnect using saved config
  if [ -f "$ADB_CONFIG" ]; then
    ADB_ADDR=$(cat "$ADB_CONFIG")
    echo "🔄 Reconnecting ADB to $ADB_ADDR..." >&2
    adb connect "$ADB_ADDR" >/dev/null 2>&1
    sleep 1
    if adb get-state 1>/dev/null 2>&1; then
      return 0
    fi
  fi

  # If still not connected, try localhost with common ports
  for PORT in 5555 37847 40619 35677 43215; do
    adb connect "localhost:$PORT" >/dev/null 2>&1
    sleep 0.5
    if adb get-state 1>/dev/null 2>&1; then
      echo "localhost:$PORT" > "$ADB_CONFIG"
      echo "✅ ADB connected on localhost:$PORT" >&2
      return 0
    fi
  done

  # Last resort: try to find the port from wireless debugging
  echo "❌ ADB not connected. Please run: adb connect localhost:PORT" >&2
  echo "   (Get PORT from Settings > Wireless Debugging)" >&2
  return 1
}

# Helper: Run command via ADB or SU fallback
run_cmd() {
  if command -v adb &>/dev/null && ensure_adb_connected; then
    adb shell "$@"
  elif command -v su &>/dev/null && su -c 'echo ok' 2>/dev/null | grep -q ok; then
    # Fallback to su if rooted
    su -c "$@"
  else
    echo "❌ Error: Neither ADB (Wireless Debugging) nor Root access available."
    echo "   Please enable Wireless Debugging and run: adb connect localhost:PORT"
    exit 1
  fi
}

case "$CMD" in

  # === SCREEN CONTROL ===
  screenshot)
    FILENAME="${1:-/sdcard/screenshot_$(date +%s).png}"
    run_cmd "screencap '$FILENAME'"
    echo "📸 Screenshot saved: $FILENAME"
    ;;

  tap)
    run_cmd "input tap $1 $2"
    echo "👆 Tapped at ($1, $2)"
    ;;

  swipe)
    run_cmd "input swipe $1 $2 $3 $4 ${5:-300}"
    echo "👆 Swiped from ($1,$2) to ($3,$4)"
    ;;

  type)
    run_cmd "input text '$*'"
    echo "⌨️ Typed: $*"
    ;;

  key)
    run_cmd "input keyevent $1"
    echo "🔘 Key pressed: $1"
    ;;

  # === APP CONTROL ===
  open-app)
    run_cmd "monkey -p $1 -c android.intent.category.LAUNCHER 1" 2>/dev/null
    echo "📱 Opened: $1"
    ;;

  kill-app)
    run_cmd "am force-stop $1"
    echo "❌ Killed: $1"
    ;;

  list-apps)
    run_cmd "pm list packages -3" | sed 's/package://' | sort
    ;;

  install-app)
    run_cmd "am start -a android.intent.action.VIEW -d 'market://details?id=$1'"
    echo "📦 Opened Play Store for: $1"
    ;;

  playstore-search)
    QUERY=$(echo "$*" | sed 's/ /+/g')
    run_cmd "am start -a android.intent.action.VIEW -d 'market://search?q=$QUERY'"
    echo "🔍 Searched Play Store for: $*"
    ;;

  youtube-search)
    QUERY=$(echo "$*" | sed 's/ /+/g')
    run_cmd "am start -a android.intent.action.VIEW -d 'https://www.youtube.com/results?search_query=$QUERY' com.google.android.youtube"
    echo "🔍 YouTube search: $*"
    ;;

  open-url)
    run_cmd "am start -a android.intent.action.VIEW -d '$1'"
    echo "🌐 Opened: $1"
    ;;

  whatsapp-send)
    NUM="$1"; shift; MSG=$(echo "$*" | sed 's/ /%20/g')
    run_cmd "am start -a android.intent.action.VIEW -d 'https://wa.me/$NUM?text=$MSG'"
    echo "📱 WhatsApp to $NUM"
    ;;

  # === SETTINGS CONTROL ===
  wifi)
    case "$1" in
      on)  run_cmd "svc wifi enable"  && echo "📶 WiFi ON" ;;
      off) run_cmd "svc wifi disable" && echo "📶 WiFi OFF" ;;
      *)   echo "Usage: wifi on|off" ;;
    esac
    ;;

  bluetooth)
    case "$1" in
      on)  run_cmd "svc bluetooth enable"  && echo "🔵 Bluetooth ON" ;;
      off) run_cmd "svc bluetooth disable" && echo "🔵 Bluetooth OFF" ;;
      *)   echo "Usage: bluetooth on|off" ;;
    esac
    ;;

  airplane)
    case "$1" in
      on)  run_cmd "cmd connectivity airplane-mode enable" && echo "✈️ Airplane Mode ON" ;;
      off) run_cmd "cmd connectivity airplane-mode disable" && echo "✈️ Airplane Mode OFF" ;;
    esac
    ;;

  brightness)
    run_cmd "settings put system screen_brightness $1"
    echo "🔆 Brightness set to $1/255"
    ;;

  # === UTILS ===
  send-sms)
    NUM="$1"; shift; MSG="$*"
    run_cmd "am start -a android.intent.action.SENDTO -d sms:$NUM --es sms_body '$MSG'"
    echo "📩 SMS Compose opened for $NUM"
    ;;

  call)
    run_cmd "am start -a android.intent.action.CALL -d tel:$1"
    echo "📞 Calling: $1"
    ;;

  battery)
    run_cmd "dumpsys battery" | grep "level"
    ;;

  info)
    echo "Android Version: $(run_cmd 'getprop ro.build.version.release')"
    echo "Model: $(run_cmd 'getprop ro.product.model')"
    ;;

  home)
    run_cmd "input keyevent 3"
    echo "🏠 Home"
    ;;

  back)
    run_cmd "input keyevent 4"
    echo "◀️ Back"
    ;;

  # === MEDIA CONTROL ===
  volume-up)
    run_cmd "input keyevent 24"
    echo "🔊 Volume Up"
    ;;

  volume-down)
    run_cmd "input keyevent 25"
    echo "🔉 Volume Down"
    ;;

  volume-mute)
    run_cmd "input keyevent 164"
    echo "🔇 Volume Muted"
    ;;

  media-play)
    run_cmd "input keyevent 126"
    echo "▶️ Media Play"
    ;;

  media-pause)
    run_cmd "input keyevent 127"
    echo "⏸️ Media Pause"
    ;;

  media-next)
    run_cmd "input keyevent 87"
    echo "⏭️ Next Track"
    ;;

  media-prev)
    run_cmd "input keyevent 88"
    echo "⏮️ Previous Track"
    ;;

  # === SCREEN CONTROL ===
  screen-on)
    run_cmd "input keyevent 224"
    echo "💡 Screen On"
    ;;

  screen-off)
    run_cmd "input keyevent 223"
    echo "🌙 Screen Off"
    ;;

  screen-lock)
    run_cmd "input keyevent 26"
    echo "🔒 Screen Locked"
    ;;

  rotation)
    case "$1" in
      auto) run_cmd "settings put system accelerometer_rotation 1" && echo "🔄 Auto-rotation ON" ;;
      off)  run_cmd "settings put system accelerometer_rotation 0" && echo "🔄 Auto-rotation OFF" ;;
      0)    run_cmd "settings put system user_rotation 0" && echo "📱 Portrait" ;;
      1)    run_cmd "settings put system user_rotation 1" && echo "📱 Landscape (90°)" ;;
      2)    run_cmd "settings put system user_rotation 2" && echo "📱 Portrait (180°)" ;;
      3)    run_cmd "settings put system user_rotation 3" && echo "📱 Landscape (270°)" ;;
      *)    echo "Usage: rotation auto|off|0|1|2|3" ;;
    esac
    ;;

  # === NOTIFICATIONS ===
  notifications)
    run_cmd "cmd statusbar expand-notifications"
    echo "🔔 Notifications opened"
    ;;

  quick-settings)
    run_cmd "cmd statusbar expand-settings"
    echo "⚙️ Quick settings opened"
    ;;

  dismiss-notifications)
    run_cmd "service call notification 1"
    echo "🔕 Notifications dismissed"
    ;;

  # === CLIPBOARD ===
  get-clipboard)
    run_cmd "service call clipboard 2 s16 com.termux" 2>/dev/null | grep -o "'[^']*'" | tr -d "'" | head -1
    ;;

  # === DEEP LINKS (NEW) ===
  google-search)
    QUERY=$(echo "$*" | sed 's/ /+/g')
    run_cmd "am start -a android.intent.action.VIEW -d 'https://www.google.com/search?q=$QUERY'"
    echo "🔍 Google search: $*"
    ;;

  maps-search)
    QUERY=$(echo "$*" | sed 's/ /+/g')
    run_cmd "am start -a android.intent.action.VIEW -d 'geo:0,0?q=$QUERY'"
    echo "🗺️ Maps search: $*"
    ;;

  maps-navigate)
    run_cmd "am start -a android.intent.action.VIEW -d 'google.navigation:q=$1'"
    echo "🧭 Navigating to: $1"
    ;;

  spotify-search)
    QUERY=$(echo "$*" | sed 's/ /%20/g')
    run_cmd "am start -a android.intent.action.VIEW -d 'spotify:search:$QUERY'"
    echo "🎵 Spotify search: $*"
    ;;

  telegram-open)
    if [ -n "$1" ]; then
      run_cmd "am start -a android.intent.action.VIEW -d 'tg://resolve?domain=$1'"
      echo "📱 Telegram: @$1"
    else
      run_cmd "monkey -p org.telegram.messenger -c android.intent.category.LAUNCHER 1" 2>/dev/null
      echo "📱 Telegram opened"
    fi
    ;;

  instagram-profile)
    run_cmd "am start -a android.intent.action.VIEW -d 'https://instagram.com/$1'"
    echo "📷 Instagram: @$1"
    ;;

  twitter-profile)
    run_cmd "am start -a android.intent.action.VIEW -d 'https://twitter.com/$1'"
    echo "🐦 Twitter: @$1"
    ;;

  email-compose)
    TO="$1"; shift; SUBJECT=$(echo "$1" | sed 's/ /%20/g'); shift; BODY=$(echo "$*" | sed 's/ /%20/g')
    run_cmd "am start -a android.intent.action.SENDTO -d 'mailto:$TO?subject=$SUBJECT&body=$BODY'"
    echo "📧 Email compose to: $TO"
    ;;

  # === SYSTEM INFO ===
  storage)
    run_cmd "df -h /sdcard" | tail -1 | awk '{print "💾 Storage: " $3 " used / " $2 " total (" $5 " used)"}'
    ;;

  memory)
    run_cmd "cat /proc/meminfo" | head -3 | awk '/MemTotal/{t=$2} /MemFree/{f=$2} /MemAvailable/{a=$2} END{printf "🧠 RAM: %.1fGB total, %.1fGB available\n", t/1024/1024, a/1024/1024}'
    ;;

  ip-address)
    run_cmd "ip addr show wlan0" 2>/dev/null | grep "inet " | awk '{print "📡 IP: " $2}'
    ;;

  wifi-info)
    run_cmd "dumpsys wifi" | grep -E "SSID|mWifiInfo" | head -2
    ;;

  # === POWER MANAGEMENT ===
  dnd)
    case "$1" in
      on)  run_cmd "cmd notification set_dnd on" && echo "🔕 Do Not Disturb ON" ;;
      off) run_cmd "cmd notification set_dnd off" && echo "🔔 Do Not Disturb OFF" ;;
      *)   echo "Usage: dnd on|off" ;;
    esac
    ;;

  flashlight)
    case "$1" in
      on)  run_cmd "cmd statusbar expand-settings && sleep 0.5 && input tap 540 400" && echo "🔦 Flashlight ON (via quick settings)" ;;
      off) run_cmd "cmd statusbar expand-settings && sleep 0.5 && input tap 540 400" && echo "🔦 Flashlight OFF (via quick settings)" ;;
      *)   echo "Usage: flashlight on|off" ;;
    esac
    ;;

  # === FILE OPERATIONS ===
  list-downloads)
    run_cmd "ls -la /sdcard/Download" | tail -20
    ;;

  list-pictures)
    run_cmd "ls -la /sdcard/DCIM/Camera" 2>/dev/null | tail -20
    ;;

  open-file)
    run_cmd "am start -a android.intent.action.VIEW -d 'file://$1' -t '*/*'"
    echo "📂 Opening: $1"
    ;;

  # === RECENT APPS ===
  recents)
    run_cmd "input keyevent 187"
    echo "📱 Recent apps"
    ;;

  split-screen)
    run_cmd "input keyevent 187 && sleep 0.5 && input keyevent 187"
    echo "📱 Split screen mode"
    ;;

  # === ADB MANAGEMENT ===
  connect-adb)
    if [ -z "$1" ]; then
      echo "Usage: connect-adb <IP:PORT> or connect-adb localhost:PORT"
      echo "Get the address from Settings > Developer Options > Wireless Debugging"
    else
      adb connect "$1"
      if adb get-state 1>/dev/null 2>&1; then
        echo "$1" > "$ADB_CONFIG"
        echo "✅ Connected and saved to config"
      fi
    fi
    ;;

  test-connection)
    echo "Testing ADB connection..."
    if ensure_adb_connected; then
      echo "✅ ADB is connected!"
      adb devices
    else
      echo "❌ ADB connection failed"
      exit 1
    fi
    ;;

  *)
    echo "Usage: bash phone_control.sh [command] [args]"
    echo ""
    echo "Screen Control:"
    echo "  screenshot, tap, swipe, type, key, home, back, recents"
    echo "  screen-on, screen-off, screen-lock, rotation"
    echo ""
    echo "Apps:"
    echo "  open-app, kill-app, list-apps, split-screen"
    echo ""
    echo "Deep Links:"
    echo "  youtube-search, google-search, maps-search, maps-navigate"
    echo "  spotify-search, playstore-search, open-url"
    echo "  whatsapp-send, telegram-open, instagram-profile, twitter-profile"
    echo "  email-compose"
    echo ""
    echo "Media:"
    echo "  volume-up, volume-down, volume-mute"
    echo "  media-play, media-pause, media-next, media-prev"
    echo ""
    echo "System:"
    echo "  wifi, bluetooth, airplane, brightness, dnd, flashlight"
    echo "  battery, storage, memory, ip-address, wifi-info, info"
    echo ""
    echo "Notifications:"
    echo "  notifications, quick-settings, dismiss-notifications"
    echo ""
    echo "Communication:"
    echo "  call, send-sms"
    echo ""
    echo "Files:"
    echo "  list-downloads, list-pictures, open-file, get-clipboard"
    echo ""
    echo "ADB:"
    echo "  connect-adb, test-connection"
    exit 1
    ;;
esac
