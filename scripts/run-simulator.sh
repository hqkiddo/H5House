#!/usr/bin/env bash
# scripts/run-simulator.sh — build and launch on iPad simulator
set -euo pipefail

cd "$(dirname "$0")/.."

SIMULATOR_NAME="${1:-iPad Pro 13-inch (M5)}"
DERIVED_DATA="build/DerivedData"
APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/H5House.app"
BUNDLE_ID="com.h5world.H5House"

step() { printf "\n\033[1;36m▸ %s\033[0m\n" "$*"; }

step "Building for simulator"
CONFIGURATION=Debug CODE_SIGNING_ALLOWED=NO ./scripts/build.sh "platform=iOS Simulator,name=$SIMULATOR_NAME"

step "Booting simulator: $SIMULATOR_NAME"
xcrun simctl boot "$SIMULATOR_NAME" 2>/dev/null || true
open -a Simulator

step "Installing app"
xcrun simctl install booted "$APP_PATH"

step "Launching app"
xcrun simctl launch booted "$BUNDLE_ID"

printf "\n\033[1;32m✓ H5House running on %s.\033[0m\n" "$SIMULATOR_NAME"
