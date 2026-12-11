#!/usr/bin/env bash
# 一键编译出未签名 .ipa —— 必须在 macOS 上运行（需要 Xcode 与 iOS SDK）
# 用法：bash build_ipa.sh
set -euo pipefail

cd "$(dirname "$0")"

PROJ="molo_ios/MoloCar.xcodeproj"
SCHEME="MoloCar"
OUT="MoloCar-unsigned.ipa"

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "✗ 没找到 xcodebuild：这台机器不是 macOS，或没装 Xcode"
  exit 1
fi

echo "==> 清理旧产物"
rm -rf build Payload "$OUT"

echo "==> 编译（Release / arm64 / 不签名）"
xcodebuild \
  -project "$PROJ" \
  -scheme "$SCHEME" \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGN_ENTITLEMENTS="" \
  build

APP=$(find build/Build/Products/Release-iphoneos -maxdepth 1 -name "MoloCar.app" | head -n 1)
if [ -z "$APP" ]; then
  echo "✗ 没找到 MoloCar.app，编译失败"
  exit 1
fi

echo "==> 打包 Payload"
mkdir -p Payload
cp -R "$APP" Payload/
zip -qry "$OUT" Payload
rm -rf Payload

echo ""
echo "✓ 完成：$(pwd)/$OUT"
ls -lh "$OUT"
echo ""
echo "提示：未签名 ipa 无法直接安装到未越狱的 iPhone，"
echo "     需要用自己的 Apple ID 重签（Sideloadly / AltStore / 开发者账号）。"