# H5House

A native iOS/iPadOS arcade game built with SwiftUI + SpriteKit — developed entirely from the command line without opening Xcode.

## Concept

"The blueprint of H5 House is fading. Rebuild it before time runs out."

An isometric, blocky creative builder with a timed **blueprint race**: match a ghost blueprint by placing and removing blocks on a small isometric plot before the clock runs out. Original art and mechanics only — no Mojang assets, names, or trademarks.

## How to play

1. From the menu, tap **Play** to start a 90-second round.
2. Pick a block (dirt, wood, stone, or glass) from the palette at the bottom.
3. Tap a highlighted cell to place the block, or toggle the hammer icon into **dig mode** and tap a placed block to remove it.
4. Match every ghost-outlined cell in the blueprint before the timer runs out — matching cells, avoiding wrong placements, and finishing with time to spare all raise your score.
5. Drag anywhere on the plot to pan the camera; tap the pause icon to freeze the clock, and the star/clock badges up top always show your live score and remaining time.
6. Finish by completing the blueprint (a win) or letting the clock hit zero (time's up) — either way you'll see your score and high score, with options to retry or head back to the menu.

Toggle sound/haptics from **Settings**; haptic feedback (light taps on block place/remove, a success/warning pulse on finish) only fires when haptics are enabled.

## Prerequisites

1. **Xcode** installed (CLI tools only — you never need to open the GUI after one-time setup)
2. **XcodeGen**: `brew install xcodegen`
3. **Apple Developer account** (free works for personal device testing; paid required for TestFlight/App Store)

### One-time setup

```bash
# Accept Xcode license
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch

# Configure signing (edit with your values)
cp Config/Local.xcconfig.example Config/Local.xcconfig
```

In Xcode (one time only): **Settings → Accounts** → add your Apple ID. This enables automatic provisioning for device installs.

Set in `Config/Local.xcconfig`:

```
BUNDLE_PREFIX = com.yourname
DEVELOPMENT_TEAM = YOURTEAMID
```

Find your Team ID at [developer.apple.com/account](https://developer.apple.com/account) → Membership details.

## Build commands

```bash
# Regenerate .xcodeproj after changing project.yml or adding files
xcodegen generate

# Fast unsigned simulator build
./scripts/build.sh

# Run unit tests (unsigned, iPad simulator)
xcodebuild test -project H5House.xcodeproj -scheme H5House \
  -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' \
  CODE_SIGNING_ALLOWED=NO -derivedDataPath build/DerivedData

# Build and run on iPad simulator
./scripts/run-simulator.sh

# Deploy to a physical iPad (USB connected)
xcrun devicectl list devices
./scripts/deploy-ios.sh <DEVICE-UDID>
```

## Project layout

```
H5House/
├── project.yml          # XcodeGen spec (source of truth)
├── Config/
│   └── Local.xcconfig   # Your team ID (gitignored)
├── H5House/             # SwiftUI + SpriteKit app source
├── scripts/             # Build & deploy automation
└── AGENTS.md            # Instructions for AI coding agents
```

## Device install notes

- First install on a physical device: **Settings → General → VPN & Device Management → Trust** your developer certificate.

## TestFlight & App Store (when ready)

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/) ($99/year)
2. Create an App ID and provisioning profile in App Store Connect
3. Archive with `xcodebuild archive` and upload via `xcrun altool` or Transporter
4. Add testers in TestFlight before public release

We'll walk through these steps together when you're ready to ship.

## License

MIT
