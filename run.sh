#!/bin/zsh
# Build Petal.AI, install it on the iPhone (cable or Wi-Fi), and launch it.
# The phone must be unlocked. The build targets generic iOS because xcodebuild
# cannot see a phone that is only on Wi-Fi; devicectl can.
set -e

DEVICE="00008110-001429A63CE1401E"   # Nick's iPhone 14 (xcrun devicectl list devices)
BUNDLE_ID="personalproject.Petal-AI"
APP="build/Build/Products/Debug-iphoneos/Petal.AI.app"

cd "$(dirname "$0")"

xcodebuild -project Petal.AI.xcodeproj -scheme Petal.AI \
  -destination "generic/platform=iOS" -derivedDataPath build \
  -allowProvisioningUpdates build -quiet

xcrun devicectl device install app --device "$DEVICE" "$APP"
xcrun devicectl device process launch --device "$DEVICE" "$BUNDLE_ID"
