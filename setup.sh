#!/bin/bash
# Installs SilverBullet and starts it at login, serving docs/ at http://127.0.0.1:8000
set -e
VERSION=2.12.1   # 2.x: last line that edits a plain folder with no accounts
DIR="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin/silverbullet"
PLIST="$HOME/Library/LaunchAgents/com.joshua.booknotes.plist"

mkdir -p "$HOME/.local/bin"
if ! "$BIN" --version 2>/dev/null | grep -q "$VERSION"; then
  ARCH=$(uname -m); [ "$ARCH" = arm64 ] && ARCH=aarch64
  TMP=$(mktemp -d)
  curl -sSL -o "$TMP/sb.zip" \
    "https://github.com/silverbulletmd/silverbullet/releases/download/$VERSION/silverbullet-server-darwin-$ARCH.zip"
  unzip -q -o "$TMP/sb.zip" -d "$TMP"
  mv "$TMP/silverbullet" "$BIN"
  chmod +x "$BIN"
  xattr -d com.apple.quarantine "$BIN" 2>/dev/null || true
  rm -rf "$TMP"
fi

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.joshua.booknotes</string>
  <key>ProgramArguments</key><array>
    <string>$BIN</string><string>--single</string><string>$DIR/docs</string>
  </array>
  <key>EnvironmentVariables</key><dict>
    <key>SB_HOSTNAME</key><string>127.0.0.1</string>
    <key>SB_PORT</key><string>8000</string>
    <key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
  </dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardErrorPath</key><string>/tmp/booknotes.log</string>
</dict></plist>
EOF
launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"
echo "Done: open http://127.0.0.1:8000"
