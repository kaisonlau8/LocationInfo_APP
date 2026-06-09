#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "正在安装 XcodeGen..."
  brew install xcodegen
fi

xcodegen generate
echo ""
echo "✅ 工程已生成: $ROOT/LocationFieldTester.xcodeproj"
echo ""
echo "推荐下一步（iOS 26.0 模拟器，无需 26.5 真机包）:"
echo "  open LocationFieldTester.xcodeproj"
echo "  # 或: ./scripts/run-simulator.sh"
