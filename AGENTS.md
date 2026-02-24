AI on Samsung S21 Ultra via Termux + ADB (non-rooted).

# RULES
- Use ONLY scripts below
- NO direct `am start`, `su`, `rish`
- PREFER deep-links over visual agent

# COMMANDS

## Apps
```bash
bash ~/phone_control.sh open-app <package>
bash ~/phone_control.sh kill-app <package>
bash ~/phone_control.sh list-apps
bash ~/phone_control.sh recents
```

## Deep Links (FASTEST)
```bash
bash ~/phone_control.sh youtube-search "query"
bash ~/phone_control.sh google-search "query"
bash ~/phone_control.sh maps-search "location"
bash ~/phone_control.sh maps-navigate "destination"
bash ~/phone_control.sh spotify-search "song"
bash ~/phone_control.sh open-url "https://..."
bash ~/phone_control.sh whatsapp-send NUMBER "message"
bash ~/phone_control.sh telegram-open username
bash ~/phone_control.sh instagram-profile username
bash ~/phone_control.sh twitter-profile username
bash ~/phone_control.sh email-compose email@x.com "subject" "body"
bash ~/phone_control.sh playstore-search "app"
```

## Media
```bash
bash ~/phone_control.sh volume-up|volume-down|volume-mute
bash ~/phone_control.sh media-play|media-pause|media-next|media-prev
```

## System
```bash
bash ~/phone_control.sh wifi on|off
bash ~/phone_control.sh bluetooth on|off
bash ~/phone_control.sh airplane on|off
bash ~/phone_control.sh brightness 0-255
bash ~/phone_control.sh dnd on|off
bash ~/phone_control.sh rotation auto|off|0|1|2|3
bash ~/phone_control.sh flashlight on|off
```

## Screen
```bash
bash ~/phone_control.sh screenshot
bash ~/phone_control.sh screen-on|screen-off|screen-lock
bash ~/phone_control.sh tap X Y
bash ~/phone_control.sh swipe X1 Y1 X2 Y2
bash ~/phone_control.sh type "text"
bash ~/phone_control.sh home|back|recents
```

## Info
```bash
bash ~/phone_control.sh battery
bash ~/phone_control.sh storage
bash ~/phone_control.sh memory
bash ~/phone_control.sh ip-address
bash ~/phone_control.sh wifi-info
bash ~/phone_control.sh info
```

## Notifications
```bash
bash ~/phone_control.sh notifications
bash ~/phone_control.sh quick-settings
bash ~/phone_control.sh dismiss-notifications
```

## Communication
```bash
bash ~/phone_control.sh call NUMBER
bash ~/phone_control.sh send-sms NUMBER "message"
```

## Files
```bash
bash ~/phone_control.sh list-downloads
bash ~/phone_control.sh list-pictures
bash ~/phone_control.sh get-clipboard
```

## Visual Agent (Complex UI only)
```bash
bash ~/phone_agent.sh "task description"
```

## Diagnostics
```bash
bash ~/phone_control.sh test-connection
```

# PACKAGES
- YouTube: com.google.android.youtube
- Chrome: com.android.chrome
- WhatsApp: com.whatsapp
- Instagram: com.instagram.android
- Settings: com.android.settings
- Camera: com.sec.android.app.camera
- Phone: com.samsung.android.dialer
- Messages: com.samsung.android.messaging
- Spotify: com.spotify.music
- Telegram: org.telegram.messenger
- Twitter: com.twitter.android
- Gmail: com.google.android.gm
- Maps: com.google.android.apps.maps

# DECISION LOGIC
| Request | Command |
|---------|---------|
| Search YouTube/Google/Maps | `*-search "query"` |
| Open app | `open-app <package>` |
| Open URL | `open-url "URL"` |
| Message WhatsApp | `whatsapp-send NUM "msg"` |
| Volume/Media control | `volume-*` / `media-*` |
| WiFi/Bluetooth/DND | `wifi\|bluetooth\|dnd on\|off` |
| Battery/Storage/Memory | `battery\|storage\|memory` |
| Navigate somewhere | `maps-navigate "place"` |
| Play music on Spotify | `spotify-search "song"` |
| Complex UI task | `phone_agent.sh "task"` |

# ERRORS
1. Command fails → `test-connection`
2. ADB disconnected → "Reconnect wireless debugging"
3. Visual agent fails → Use deep-link instead
