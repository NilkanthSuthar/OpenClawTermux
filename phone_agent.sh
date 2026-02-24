#!/data/data/com.termux/files/usr/bin/bash
# ============================================
# 🤖 Autonomous Phone Agent (ADB-Compatible)
# Screenshot → Gemini Vision → Actions → Repeat
# ============================================

MODEL="gemini-2.5-flash-lite"
MAX_STEPS=15
SCREENSHOT_PATH="/sdcard/agent_screen.png"
PAYLOAD_FILE="/sdcard/agent_payload.json"
RESPONSE_FILE="/sdcard/agent_response.json"
ADB_CONFIG="$HOME/.openclaw_adb_config"

# Ensure ADB is connected
ensure_adb() {
  if adb get-state 1>/dev/null 2>&1; then
    return 0
  fi
  if [ -f "$ADB_CONFIG" ]; then
    adb connect "$(cat "$ADB_CONFIG")" >/dev/null 2>&1
    sleep 1
    adb get-state 1>/dev/null 2>&1 && return 0
  fi
  echo "❌ ADB not connected. Visual agent requires screen control." >&2
  return 1
}

# Run command via ADB or SU
rcmd() {
  if command -v adb &>/dev/null && ensure_adb; then
    adb shell "$@"
  elif command -v su &>/dev/null && su -c 'echo ok' 2>/dev/null | grep -q ok; then
    su -c "$@"
  else
    echo "❌ No privilege access (ADB or root)" >&2
    return 1
  fi
}

# Auto-detect screen size
SCREEN_SIZE=$(rcmd "wm size" 2>/dev/null | grep -o '[0-9]*x[0-9]*' | tail -1)
SCREEN_W=$(echo "$SCREEN_SIZE" | cut -dx -f1)
SCREEN_H=$(echo "$SCREEN_SIZE" | cut -dx -f2)
[ -z "$SCREEN_W" ] && SCREEN_W=1080
[ -z "$SCREEN_H" ] && SCREEN_H=2400
CENTER_X=$((SCREEN_W / 2))
echo "📱 Screen: ${SCREEN_W}x${SCREEN_H}"

# Load API key
load_api_key() {
    local AUTH_FILE="$HOME/.openclaw/agents/main/agent/auth-profiles.json"
    if [ -f "$AUTH_FILE" ]; then
        grep -o '"key"[[:space:]]*:[[:space:]]*"[^"]*"' "$AUTH_FILE" | head -1 | sed 's/.*"key"[[:space:]]*:[[:space:]]*"//;s/"$//'
    else
        echo "$GEMINI_API_KEY"
    fi
}

# Execute an action on the phone
do_action() {
    local ATYPE="$1"
    case "$ATYPE" in
        tap)
            rcmd "input tap $2 $3" 2>/dev/null
            echo "  👆 Tap ($2, $3)"
            ;;
        swipe)
            rcmd "input swipe $2 $3 $4 $5 ${6:-300}" 2>/dev/null
            echo "  👆 Swipe ($2,$3)→($4,$5)"
            ;;
        type)
            local ESCAPED=$(echo "$2" | sed 's/ /%s/g')
            rcmd "input text '$ESCAPED'" 2>/dev/null
            echo "  ⌨️ Type: $2"
            ;;
        key)
            rcmd "input keyevent $2" 2>/dev/null
            echo "  🔘 Key: $2"
            ;;
        open_app)
            rcmd "monkey -p $2 -c android.intent.category.LAUNCHER 1" 2>/dev/null
            echo "  📱 Open: $2"
            sleep 2
            ;;
        scroll_down)
            rcmd "input swipe $CENTER_X $((SCREEN_H*7/10)) $CENTER_X $((SCREEN_H*3/10)) 300" 2>/dev/null
            echo "  ⬇️ Scroll down"
            ;;
        scroll_up)
            rcmd "input swipe $CENTER_X $((SCREEN_H*3/10)) $CENTER_X $((SCREEN_H*7/10)) 300" 2>/dev/null
            echo "  ⬆️ Scroll up"
            ;;
        go_home)
            rcmd "input keyevent 3" 2>/dev/null
            echo "  🏠 Home"
            ;;
        go_back)
            rcmd "input keyevent 4" 2>/dev/null
            echo "  ◀️ Back"
            ;;
        long_press)
            rcmd "input swipe $2 $3 $2 $3 ${4:-800}" 2>/dev/null
            echo "  👆 Long press ($2, $3)"
            ;;
        double_tap)
            rcmd "input tap $2 $3" 2>/dev/null
            sleep 0.1
            rcmd "input tap $2 $3" 2>/dev/null
            echo "  👆👆 Double tap ($2, $3)"
            ;;
        open_notifications)
            rcmd "cmd statusbar expand-notifications" 2>/dev/null
            echo "  🔔 Notifications opened"
            ;;
        open_quick_settings)
            rcmd "cmd statusbar expand-settings" 2>/dev/null
            echo "  ⚙️ Quick settings opened"
            ;;
        screenshot_save)
            local TS=$(date +%s)
            rcmd "screencap -p /sdcard/screenshot_${TS}.png" 2>/dev/null
            echo "  📸 Screenshot saved: /sdcard/screenshot_${TS}.png"
            ;;
        clear_text)
            rcmd "input keyevent 29 --longpress" 2>/dev/null  # Ctrl+A
            sleep 0.1
            rcmd "input keyevent 67" 2>/dev/null  # Delete
            echo "  🗑️ Text cleared"
            ;;
        enter)
            rcmd "input keyevent 66" 2>/dev/null
            echo "  ⏎ Enter pressed"
            ;;
        wait)
            echo "  ⏳ Wait ${2:-1}s"
            sleep "${2:-1}"
            ;;
        done)
            echo "  ✅ $2"
            ;;
    esac
}

if [ -z "$1" ]; then
    echo "🤖 Phone Agent"
    echo 'Usage: bash phone_agent.sh "<task>"'
    exit 0
fi

TASK="$*"
API_KEY=$(load_api_key)
[ -z "$API_KEY" ] && echo "❌ No API key!" && exit 1

echo ""
echo "🤖 PHONE AGENT v2"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 Task: $TASK"
echo "🧠 Model: $MODEL"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

HISTORY=""
URL="https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${API_KEY}"
SYSTEM="You are an Android phone agent (${SCREEN_W}x${SCREEN_H}). You see a screenshot and UI elements with coordinates. Use UI element coordinates for precision.\n\nACTIONS (JSON only):\n{\"thought\": \"what I see and plan\", \"actions\": [{\"action\": \"tap\", \"x\": ${CENTER_X}, \"y\": 500}]}\n\nAction types:\n- tap(x,y) - single tap\n- double_tap(x,y) - double tap\n- long_press(x,y,duration) - long press (default 800ms)\n- swipe(x1,y1,x2,y2) - swipe gesture\n- type(text) - type text (keyboard must be visible)\n- clear_text - clear current text field\n- enter - press enter key\n- key(code) - keycode: 3=HOME 4=BACK 66=ENTER\n- open_app(package) - launch app\n- scroll_down, scroll_up - scroll page\n- go_home, go_back - navigation\n- open_notifications, open_quick_settings - panels\n- screenshot_save - save screenshot\n- wait(seconds) - pause\n- done(message) - task complete\n\nPackages: com.whatsapp, com.google.android.youtube, com.instagram.android, com.android.chrome, com.android.settings, com.spotify.music, org.telegram.messenger\n\nRULES:\n1. JSON only, 1-2 actions per step.\n2. PREFER UI element coordinates over guessing.\n3. If tap fails, try different coordinates or long_press.\n4. Type only when keyboard is visible. Use clear_text first if needed.\n5. Use open_app to launch apps, wait 2-3s.\n6. Use done when complete."

for STEP in $(seq 1 $MAX_STEPS); do
    echo ""
    echo "── STEP $STEP/$MAX_STEPS ──"
    echo "  📸 Capturing..."
    rcmd "screencap -p $SCREENSHOT_PATH" 2>/dev/null
    sleep 0.5
    [ ! -s "$SCREENSHOT_PATH" ] && echo "  ❌ Screenshot failed" && sleep 1 && continue

    echo "  🔍 Reading UI..."
    rcmd "uiautomator dump /sdcard/ui.xml" 2>/dev/null
    sleep 0.3
    UI_ELEMENTS=$(rcmd "cat /sdcard/ui.xml" 2>/dev/null | grep -o 'text="[^"]*"[^>]*bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -20 | while read -r line; do
        txt=$(echo "$line" | sed -n 's/.*text="\([^"]*\)".*/\1/p')
        bnds=$(echo "$line" | sed -n 's/.*bounds="\([^"]*\)".*/\1/p')
        x1=$(echo "$bnds" | sed 's/\[//g;s/\]/ /g' | awk '{print $1}' | cut -d, -f1)
        y1=$(echo "$bnds" | sed 's/\[//g;s/\]/ /g' | awk '{print $1}' | cut -d, -f2)
        x2=$(echo "$bnds" | sed 's/\[//g;s/\]/ /g' | awk '{print $2}' | cut -d, -f1)
        y2=$(echo "$bnds" | sed 's/\[//g;s/\]/ /g' | awk '{print $2}' | cut -d, -f2)
        if [ -n "$x1" ] && [ -n "$y1" ] && [ -n "$x2" ] && [ -n "$y2" ]; then
            cx=$(( (x1 + x2) / 2 )); cy=$(( (y1 + y2) / 2 ))
            [ -n "$txt" ] && echo "$txt center($cx,$cy)"
        fi
    done 2>/dev/null)
    UI_COUNT=$(echo "$UI_ELEMENTS" | grep -c "center" 2>/dev/null)
    echo "  📋 $UI_COUNT elements"

    ESCAPED_TASK=$(echo "$TASK" | sed 's/"/\\"/g')
    ESCAPED_UI=$(echo "$UI_ELEMENTS" | tr '\n' ' ' | sed 's/"/\\"/g')
    USER_MSG="TASK: ${ESCAPED_TASK}. Step ${STEP}/${MAX_STEPS}. ${HISTORY}UI Elements: ${ESCAPED_UI}. Analyze screenshot and UI elements, respond JSON only."

    rm -f "$PAYLOAD_FILE" 2>/dev/null
    printf '{"systemInstruction":{"parts":[{"text":"%s"}]},"contents":[{"parts":[{"inline_data":{"mimeType":"image/png","data":"' "$SYSTEM" > "$PAYLOAD_FILE"
    base64 "$SCREENSHOT_PATH" | tr -d '\n' >> "$PAYLOAD_FILE"
    printf '"}},{"text":"%s"}]}],"generationConfig":{"temperature":0.2,"maxOutputTokens":512,"responseMimeType":"application/json"}}' "$USER_MSG" >> "$PAYLOAD_FILE"

    PAYLOAD_SIZE=$(wc -c < "$PAYLOAD_FILE")
    echo "  📦 Payload: ${PAYLOAD_SIZE} bytes"
    echo "  🧠 Asking Gemini..."

    HTTP_CODE=$(curl -s -w "%{http_code}" -o "$RESPONSE_FILE" -X POST "$URL" -H "Content-Type: application/json" -d "@${PAYLOAD_FILE}" --connect-timeout 15 --max-time 45 2>/dev/null)

    if [ "$HTTP_CODE" != "200" ]; then
        echo "  ❌ API error: HTTP $HTTP_CODE"
        [ -f "$RESPONSE_FILE" ] && ERROR_MSG=$(grep -oP '"message"\s*:\s*"\K[^"]*' "$RESPONSE_FILE" | head -1) && echo "  ❌ $ERROR_MSG"
        [ "$HTTP_CODE" = "429" ] && echo "  ⏳ Rate limited, waiting 10s..." && sleep 10
        continue
    fi

    RESPONSE_TEXT=$(sed -n 's/.*"text"[[:space:]]*:[[:space:]]*"\(.*\)"/\1/p' "$RESPONSE_FILE" | head -1)
    [ -z "$RESPONSE_TEXT" ] && echo "  ⚠️ Empty response" && continue
    CLEAN=$(echo "$RESPONSE_TEXT" | sed 's/\\"/"/g; s/\\n/ /g; s/\\t/ /g')
    THOUGHT=$(echo "$CLEAN" | sed -n 's/.*"thought"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
    [ -z "$THOUGHT" ] && THOUGHT="thinking..."
    echo "  💭 $THOUGHT"

    ACTED=false
    if echo "$CLEAN" | grep -q '"done"'; then
        DONE_MSG=$(echo "$CLEAN" | sed -n 's/.*"message"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
        echo ""; echo "  ✅ DONE: $DONE_MSG"; break
    fi
    APP_PKG=$(echo "$CLEAN" | sed -n 's/.*"open_app".*"package"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
    [ -n "$APP_PKG" ] && do_action "open_app" "$APP_PKG" && ACTED=true
    if echo "$CLEAN" | grep -q '"tap"'; then
        X=$(echo "$CLEAN" | sed -n 's/.*"tap".*"x"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        Y=$(echo "$CLEAN" | sed -n 's/.*"tap".*"y"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        [ -n "$X" ] && [ -n "$Y" ] && do_action "tap" "$X" "$Y" && ACTED=true
    fi
    if echo "$CLEAN" | grep -q '"type"'; then
        TYPE_TEXT=$(echo "$CLEAN" | sed -n 's/.*"type".*"text"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
        [ -n "$TYPE_TEXT" ] && do_action "type" "$TYPE_TEXT" && ACTED=true
    fi
    if echo "$CLEAN" | grep -q '"key"'; then
        KEY_CODE=$(echo "$CLEAN" | sed -n 's/.*"key".*"code"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        [ -n "$KEY_CODE" ] && do_action "key" "$KEY_CODE" && ACTED=true
    fi
    echo "$CLEAN" | grep -q '"scroll_down"' && do_action "scroll_down" && ACTED=true
    echo "$CLEAN" | grep -q '"scroll_up"' && do_action "scroll_up" && ACTED=true
    echo "$CLEAN" | grep -q '"go_back"' && do_action "go_back" && ACTED=true
    echo "$CLEAN" | grep -q '"go_home"' && do_action "go_home" && ACTED=true
    echo "$CLEAN" | grep -q '"open_notifications"' && do_action "open_notifications" && ACTED=true
    echo "$CLEAN" | grep -q '"open_quick_settings"' && do_action "open_quick_settings" && ACTED=true
    echo "$CLEAN" | grep -q '"screenshot_save"' && do_action "screenshot_save" && ACTED=true
    echo "$CLEAN" | grep -q '"clear_text"' && do_action "clear_text" && ACTED=true
    echo "$CLEAN" | grep -q '"enter"' && do_action "enter" && ACTED=true
    if echo "$CLEAN" | grep -q '"long_press"'; then
        LPX=$(echo "$CLEAN" | sed -n 's/.*"long_press".*"x"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        LPY=$(echo "$CLEAN" | sed -n 's/.*"long_press".*"y"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        LPD=$(echo "$CLEAN" | sed -n 's/.*"long_press".*"duration"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        [ -n "$LPX" ] && [ -n "$LPY" ] && do_action "long_press" "$LPX" "$LPY" "${LPD:-800}" && ACTED=true
    fi
    if echo "$CLEAN" | grep -q '"double_tap"'; then
        DTX=$(echo "$CLEAN" | sed -n 's/.*"double_tap".*"x"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        DTY=$(echo "$CLEAN" | sed -n 's/.*"double_tap".*"y"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        [ -n "$DTX" ] && [ -n "$DTY" ] && do_action "double_tap" "$DTX" "$DTY" && ACTED=true
    fi
    if echo "$CLEAN" | grep -q '"wait"'; then
        WAIT_SECS=$(echo "$CLEAN" | sed -n 's/.*"wait".*"seconds"[[:space:]]*:[[:space:]]*\([0-9.]*\).*/\1/p')
        [ -n "$WAIT_SECS" ] && do_action "wait" "$WAIT_SECS" && ACTED=true
    fi
    if echo "$CLEAN" | grep -q '"swipe"'; then
        SX1=$(echo "$CLEAN" | sed -n 's/.*"swipe".*"x1"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        SY1=$(echo "$CLEAN" | sed -n 's/.*"swipe".*"y1"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        SX2=$(echo "$CLEAN" | sed -n 's/.*"swipe".*"x2"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        SY2=$(echo "$CLEAN" | sed -n 's/.*"swipe".*"y2"[[:space:]]*:[[:space:]]*\([0-9]*\).*/\1/p')
        [ -n "$SX1" ] && do_action "swipe" "$SX1" "$SY1" "$SX2" "$SY2" && ACTED=true
    fi
    [ "$ACTED" = "false" ] && echo "  ⚠️ No actions parsed"
    HISTORY="Previous: ${THOUGHT}. "
    sleep 1
done
rm -f "$PAYLOAD_FILE" "$PAYLOAD_FILE.head" "$PAYLOAD_FILE.tmp" "$RESPONSE_FILE" 2>/dev/null
echo ""; echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"; echo "🏁 Agent finished ($STEP steps)"
