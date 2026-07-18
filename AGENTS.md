# H5House — Agent Instructions

Headless iOS development. Xcode.app is installed but should not be opened for routine work.

## Build commands

```bash
# Regenerate Xcode project after changing project.yml or adding source files
xcodegen generate

# Fast unsigned simulator compile check
./scripts/build.sh

# Unit tests (unsigned simulator)
xcodebuild test -project H5House.xcodeproj -scheme H5House \
  -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' \
  CODE_SIGNING_ALLOWED=NO -derivedDataPath build/DerivedData

# Build and launch on iPad simulator
./scripts/run-simulator.sh

# Deploy to physical device (requires Config/Local.xcconfig with DEVELOPMENT_TEAM)
xcrun devicectl list devices
./scripts/deploy-ios.sh <DEVICE-UDID>
```

`./scripts/build.sh` uses `CODE_SIGNING_ALLOWED=NO` for fast local checks. Device deploy uses automatic signing with `-allowProvisioningUpdates`.

## Project structure

- `project.yml` — XcodeGen spec; only this is committed, not `.xcodeproj`
- `Config/Local.xcconfig` — team ID and bundle prefix (gitignored)
- `H5House/` — SwiftUI + SpriteKit source
- `scripts/` — build and deploy automation

## Adding source files

1. Add `.swift` files under `H5House/` or `H5HouseTests/`
2. Run `xcodegen generate`
3. Run `./scripts/build.sh` and `xcodebuild test` (see Build commands) to verify

## Signing

- Simulator builds: no signing needed
- Device builds: require `DEVELOPMENT_TEAM` in `Config/Local.xcconfig` and Apple ID signed into Xcode (one-time GUI setup)
- App Store / TestFlight: paid Apple Developer Program membership

## Conventions

- Swift 6, SwiftUI + SpriteKit, `@Observable` for app state
- iOS 18+ deployment target
- iPhone and iPad (`TARGETED_DEVICE_FAMILY = 1,2`)
- Original blocky/isometric art only — no Mojang assets, names, or trademarks
- No networking, Game Center, IAP, or ads in the bootstrap milestone
