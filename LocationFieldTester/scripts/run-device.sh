#!/usr/bin/env bash
# 构建并安装到已连接的 iPhone（需 Xcode 已登录 Apple ID 且自动签名可用）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

DEVICE_ID="${DEVICE_ID:-00008130-001858DE34A3001C}"
TEAM_ID="${TEAM_ID:-Y7H9JGX8WL}"

echo "▶ 构建并部署到已连接设备 (${DEVICE_ID})..."

xcodebuild \
  -project LocationFieldTester.xcodeproj \
  -target LocationFieldTester \
  -sdk iphoneos26.5 \
  -configuration Debug \
  -destination "id=${DEVICE_ID}" \
  DEVELOPMENT_TEAM="${TEAM_ID}" \
  -allowProvisioningUpdates \
  build

APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData/LocationFieldTester-*/Build/Products/Debug-iphoneos \
  -name "LocationFieldTester.app" -maxdepth 1 2>/dev/null | head -1)

if [[ -z "$APP_PATH" ]]; then
  echo "❌ 未找到 .app，请检查构建日志"
  exit 1
fi

echo "▶ 安装到手机..."
xcrun devicectl device install app --device "$DEVICE_ID" "$APP_PATH"

echo "✅ 已安装。请在手机上允许定位权限；首次安装需在 设置→通用→VPN与设备管理 信任开发者。"
