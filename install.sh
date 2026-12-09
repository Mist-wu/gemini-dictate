#!/bin/zsh
# 构建 GeminiDictate.app 并注册为开机自启的 LaunchAgent。重复运行即可更新。
set -euo pipefail
cd "$(dirname "$0")"
DIR="$PWD"
APP="$DIR/GeminiDictate.app"
LABEL="com.wu.gemini-dictate"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/gemini-dictate.log"

# 1. venv
[[ -x .venv/bin/python ]] || { uv venv -q --python 3.12 .venv; }
uv pip install -q --python .venv/bin/python sounddevice numpy pynput websockets

# 本地词库：第一次安装时从示例复制，之后不覆盖
[[ -f vocab.txt ]] || cp vocab.example.txt vocab.txt

# 2. App 包
mkdir -p "$APP/Contents/MacOS"
clang -O2 -DPROJECT_DIR="\"$DIR\"" -o "$APP/Contents/MacOS/GeminiDictate" launcher.c
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$LABEL</string>
  <key>CFBundleName</key><string>GeminiDictate</string>
  <key>CFBundleExecutable</key><string>GeminiDictate</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSUIElement</key><true/>
  <key>NSMicrophoneUsageDescription</key><string>按住快捷键时录下你的语音，用于转写成文字。</string>
</dict></plist>
EOF
codesign --force --sign - "$APP"

# 3. LaunchAgent
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/GeminiDictate</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
  <key>ThrottleInterval</key><integer>10</integer>
  <key>ProcessType</key><string>Interactive</string>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict></plist>
EOF

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "已安装：$LABEL，日志在 $LOG"
