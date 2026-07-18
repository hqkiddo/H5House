#!/usr/bin/env bash
# scripts/deploy-ios.sh — build signed app and install on a connected iPhone/iPad
set -euo pipefail

cd "$(dirname "$0")/.."

DEVICE_UDID="${1:-}"
BUILD_DIR="build/ios"
APP_PATH=""

step() { printf "\n\033[1;36m▸ %s\033[0m\n" "$*"; }
fail() { printf "\n\033[1;31m✗ %s\033[0m\n" "$*" >&2; exit 1; }

step "Pre-flight"
command -v xcodegen >/dev/null || fail "xcodegen not installed (brew install xcodegen)."
[ -f Config/Local.xcconfig ] || fail "Missing Config/Local.xcconfig — copy from Config/Local.xcconfig.example and set DEVELOPMENT_TEAM."

if [ -z "$DEVICE_UDID" ]; then
  step "Listing connected devices"
  xcrun devicectl list devices || fail "No devices found. Connect your iPad via USB and trust this Mac."
  echo ""
  echo "Usage: ./scripts/deploy-ios.sh <DEVICE-UDID>"
  echo "Copy the UDID from the list above."
  exit 1
fi

step "Regenerating Xcode project"
xcodegen generate

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Build for the connected device (registers UDID + provisioning profile).
# generic/platform=iOS archive fails when the team has no registered devices yet.
step "Building for device $DEVICE_UDID (signed)"
xcodebuild \
  -project H5House.xcodeproj \
  -scheme H5House \
  -configuration Release \
  -destination "id=$DEVICE_UDID" \
  -allowProvisioningUpdates \
  -derivedDataPath "$BUILD_DIR/DerivedData" \
  build

APP_PATH="$BUILD_DIR/DerivedData/Build/Products/Release-iphoneos/H5House.app"
[ -d "$APP_PATH" ] || fail "Built app not found at $APP_PATH"

step "Installing on device $DEVICE_UDID"
xcrun devicectl device install app --device "$DEVICE_UDID" "$APP_PATH"

printf "\n\033[1;32m✓ H5House installed on device.\033[0m\n"
echo "If this is the first install, you may need to trust the developer certificate on the device:"
echo "Settings → General → VPN & Device Management → Developer App → Trust"
