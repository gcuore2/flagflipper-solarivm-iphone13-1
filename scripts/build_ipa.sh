#!/bin/bash
set -euo pipefail

rm -rf build/
mkdir -p build

echo "Build Started!"
echo

xcodebuild \
  -project Terminus.xcodeproj \
  -scheme Terminus \
  -configuration Release \
  -sdk iphoneos \
  -arch arm64e \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  archive \
  -archivePath "$PWD/build/Terminus.xcarchive" 2>&1 | tee build/xcodebuild.log
XC_EXIT=${PIPESTATUS[0]}
if [ "$XC_EXIT" -ne 0 ]; then
  echo ""; echo "=== LAST 60 LINES OF RAW LOG ==="; tail -60 build/xcodebuild.log; echo "==="
  exit "$XC_EXIT"
fi

APP_PATH="$PWD/build/Terminus.xcarchive/Products/Applications/Terminus.app"
if [ ! -d "$APP_PATH" ]; then
  echo "Missing app at $APP_PATH"
  exit 1
fi
rm -rf "$PWD/build/Payload"
mkdir -p "$PWD/build/Payload"
cp -R "$APP_PATH" "$PWD/build/Payload/"

if ! command -v ldid >/dev/null 2>&1; then
  echo "ERROR: ldid not installed. Install with: brew install ldid" >&2
  exit 1
fi
ldid -Ssrc/entitlements.plist "$PWD/build/Payload/Terminus.app/Terminus"
(cd "$PWD/build" && /usr/bin/zip -qry FlagFlipper.ipa Payload)

echo
echo "build successful!"
echo "ipa at: build/FlagFlipper.ipa"
exit 0
