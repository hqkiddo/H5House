#!/usr/bin/env bash
# scripts/build.sh — fast unsigned compile check (simulator or device SDK)
set -euo pipefail

cd "$(dirname "$0")/.."

DESTINATION="${1:-generic/platform=iOS Simulator}"
CONFIGURATION="${CONFIGURATION:-Debug}"
SIGNING="${CODE_SIGNING_ALLOWED:-NO}"

step() { printf "\n\033[1;36m▸ %s\033[0m\n" "$*"; }
fail() { printf "\n\033[1;31m✗ %s\033[0m\n" "$*" >&2; exit 1; }

step "Pre-flight"
command -v xcodegen >/dev/null || fail "xcodegen not installed (brew install xcodegen)."

step "Regenerating Xcode project"
xcodegen generate

step "Building H5House ($CONFIGURATION)"
xcodebuild \
  -project H5House.xcodeproj \
  -scheme H5House \
  -configuration "$CONFIGURATION" \
  -destination "$DESTINATION" \
  CODE_SIGNING_ALLOWED="$SIGNING" \
  -derivedDataPath build/DerivedData \
  build

printf "\n\033[1;32m✓ Build succeeded.\033[0m\n"
