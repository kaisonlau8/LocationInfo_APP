#!/usr/bin/env bash
# 在已安装的 iOS 26.0 模拟器上构建并运行（无需下载 iOS 26.5 真机支持包）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

SCHEME="LocationFieldTester"
PROJECT="LocationFieldTester.xcodeproj"
BUNDLE_ID="com.sm.lc.LocationFieldTester"
# iOS 26.0 运行时下的默认模拟器；可按需改成 iPhone 17 Pro 等
SIM_NAME="${SIM_NAME:-iPhone 17 Pro Max}"
SIM_OS="${SIM_OS:-26.0}"

DESTINATION="platform=iOS Simulator,name=${SIM_NAME},OS=${SIM_OS}"

echo "▶ 目标: ${SIM_NAME} (iOS ${SIM_OS})"
echo "▶ 构建中..."

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -sdk iphonesimulator \
  -destination "$DESTINATION" \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO \
  build

APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData/LocationFieldTester-*/Build/Products/Debug-iphonesimulator \
  -name "LocationFieldTester.app" -maxdepth 1 2>/dev/null | head -1)

if [[ -z "$APP_PATH" ]]; then
  echo "❌ 未找到构建产物 LocationFieldTester.app"
  exit 1
fi

SIM_UDID=$("$DEVELOPER_DIR/usr/bin/xcrun" simctl list devices available -j \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
name = '${SIM_NAME}'
os_prefix = '${SIM_OS}'
for runtime, devices in data.get('devices', {}).items():
    if 'iOS-' + os_prefix.replace('.', '-') not in runtime and f'iOS-{os_prefix.split(\".\")[0]}' not in runtime:
        continue
    for d in devices:
        if d.get('name') == name and d.get('isAvailable'):
            print(d['udid'])
            sys.exit(0)
sys.exit(1)
" 2>/dev/null || true)

if [[ -z "${SIM_UDID:-}" ]]; then
  echo "⚠️  未精确匹配 UDID，尝试用 xcodebuild 解析..."
  SIM_UDID=$(
    xcodebuild -project "$PROJECT" -scheme "$SCHEME" -sdk iphonesimulator \
      -destination "$DESTINATION" -showdestinations 2>/dev/null \
      | awk -F'id=' '/platform:iOS Simulator/ {gsub(/,.*$/, "", $2); print $2; exit}'
  )
fi

if [[ -z "${SIM_UDID:-}" ]]; then
  echo "❌ 找不到模拟器: ${SIM_NAME} iOS ${SIM_OS}"
  echo "   请运行: xcrun simctl list devices available"
  exit 1
fi

echo "▶ 启动模拟器 ${SIM_UDID}..."
xcrun simctl boot "$SIM_UDID" 2>/dev/null || true
open -a Simulator

echo "▶ 安装并启动 App..."
xcrun simctl install "$SIM_UDID" "$APP_PATH"
xcrun simctl launch "$SIM_UDID" "$BUNDLE_ID"

echo "✅ 已在 iOS ${SIM_OS} 模拟器运行。模拟定位: Xcode → Debug → Simulate Location"
