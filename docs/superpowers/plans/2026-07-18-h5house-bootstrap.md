# H5House Bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a playable H5House isometric blueprint-race vertical slice on simulator and HenrikPad, with H5World-parity headless tooling, then push `hqkiddo/H5House`.

**Architecture:** SwiftUI shell (`AppModel` + menu/settings/play) hosts a SpriteKit `GameScene` isometric builder. Pure Swift `GridModel` / blueprint / scoring are unit-tested; SpriteKit renders and handles taps.

**Tech Stack:** Swift 6, SwiftUI, SpriteKit, `@Observable`, XcodeGen, xcodebuild, iOS 18.0+, UserDefaults.

**Spec:** `docs/superpowers/specs/2026-07-18-h5house-bootstrap-design.md`

## Global Constraints

- Bundle ID: `com.h5world.H5House` (`BUNDLE_PREFIX = com.h5world`)
- Display name / target: `H5House`
- Category: `public.app-category.games`
- Swift 6.0, iOS 18.0+, `TARGETED_DEVICE_FAMILY = 1,2`
- XcodeGen `project.yml` is source of truth — commit yml, not `.xcodeproj`
- `Config/Local.xcconfig` gitignored; example uses placeholders; local pre-fill `DEVELOPMENT_TEAM = 4WU84842PH`
- Scripts: `build.sh` (unsigned simulator), `run-simulator.sh` (iPad Pro 13-inch M5), `deploy-ios.sh <UDID>` via `-destination "id=$UDID"` + `devicectl` (never `generic/platform=iOS` archive for first install)
- No networking, Game Center, IAP, ads, Mojang IP/assets
- Original blocky isometric look; story line: “The blueprint of H5 House is fading. Rebuild it before time runs out.”
- Device for deploy: HenrikPad UDID `90399430-2287-5009-999A-220FD1223C84`
- Work on feature branch / worktree — do not force-push

## File structure

```
H5House/
├── project.yml
├── Config/Local.xcconfig.example
├── Config/Local.xcconfig          # gitignored
├── .gitignore
├── LICENSE
├── README.md
├── AGENTS.md
├── scripts/build.sh
├── scripts/run-simulator.sh
├── scripts/deploy-ios.sh
├── H5House/
│   ├── H5HouseApp.swift
│   ├── Info.plist                 # generated via project.yml info path
│   ├── H5House.entitlements
│   ├── Models/
│   │   ├── AppModel.swift
│   │   ├── BlockType.swift
│   │   ├── GridModel.swift
│   │   ├── Blueprint.swift
│   │   └── ScoreCalculator.swift
│   ├── Game/
│   │   ├── GameScene.swift
│   │   ├── IsometricMath.swift
│   │   └── GameSceneBridge.swift
│   ├── Views/
│   │   ├── RootView.swift
│   │   ├── MainMenuView.swift
│   │   ├── HowToPlayView.swift
│   │   ├── SettingsView.swift
│   │   ├── PlayContainerView.swift
│   │   ├── PauseOverlay.swift
│   │   └── ResultsOverlay.swift
│   └── Assets.xcassets/...
└── H5HouseTests/
    ├── GridModelTests.swift
    ├── ScoreCalculatorTests.swift
    └── AppModelTests.swift
```

---

### Task 1: Headless project scaffold + empty app builds

**Files:**
- Create: `project.yml`, `Config/Local.xcconfig.example`, `Config/Local.xcconfig`, `.gitignore`, `LICENSE`, `README.md`, `AGENTS.md`, `scripts/build.sh`, `scripts/run-simulator.sh`, `scripts/deploy-ios.sh`, `H5House/H5HouseApp.swift`, `H5House/Views/RootView.swift`, `H5House/H5House.entitlements`, `H5House/Assets.xcassets/**` (AppIcon placeholder, AccentColor, LaunchBackground, LaunchIcon), `H5HouseTests/ScaffoldSmokeTests.swift`
- Modify: none

**Interfaces:**
- Consumes: none
- Produces: XcodeGen project that builds target `H5House` with bundle `com.h5world.H5House`; scripts matching H5World behavior with H5House names

- [ ] **Step 1: Write failing smoke test file**

Create `H5HouseTests/ScaffoldSmokeTests.swift`:

```swift
import XCTest
@testable import H5House

final class ScaffoldSmokeTests: XCTestCase {
    func testAppNameConstant() {
        XCTAssertEqual(H5HouseApp.displayName, "H5House")
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
xcodegen generate
xcodebuild test -project H5House.xcodeproj -scheme H5House \
  -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' \
  CODE_SIGNING_ALLOWED=NO -derivedDataPath build/DerivedData
```

Expected: FAIL (missing types / project incomplete)

- [ ] **Step 3: Create project.yml**

Mirror H5World’s `project.yml` with these exact differences:
- `name: H5House`
- `PRODUCT_BUNDLE_IDENTIFIER: $(BUNDLE_PREFIX).H5House`
- Target `H5House`, tests `H5HouseTests`
- `INFOPLIST_KEY_LSApplicationCategoryType: public.app-category.games`
- Display name `H5House`
- Launch screen via `UILaunchScreen` with `LaunchBackground` / `LaunchIcon`
- No photo/camera usage strings
- Empty entitlements plist

- [ ] **Step 4: Create config, gitignore, scripts, MIT LICENSE, README, AGENTS.md**

`Config/Local.xcconfig.example`:

```
BUNDLE_PREFIX = com.yourname
DEVELOPMENT_TEAM = YOURTEAMID
```

`Config/Local.xcconfig` (gitignored):

```
BUNDLE_PREFIX = com.h5world
DEVELOPMENT_TEAM = 4WU84842PH
```

Scripts: copy H5World scripts renaming H5World→H5House and bundle `com.h5world.H5House`. `deploy-ios.sh` must build with `-destination "id=$DEVICE_UDID" -allowProvisioningUpdates` then `xcrun devicectl device install app`.

`.gitignore`: same spirit as H5World (`*.xcodeproj`, `build/`, `Config/Local.xcconfig`, xcuserdata, etc.).

`AGENTS.md` / `README.md`: adapt H5World docs for H5House arcade bootstrap commands.

- [ ] **Step 5: Minimal SwiftUI app + assets**

`H5HouseApp.swift`:

```swift
import SwiftUI

@main
struct H5HouseApp: App {
    static let displayName = "H5House"

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
```

`RootView.swift`: simple `Text("H5House")` centered on colored background for now.

Generate a solid-color 1024×1024 PNG for AppIcon via `sips`/`python3` (no Pillow required — use pure Python zlib PNG or copy/adapt from a generated solid). LaunchIcon can be a smaller solid/block glyph.

- [ ] **Step 6: Verify build + tests pass**

```bash
chmod +x scripts/*.sh
./scripts/build.sh "platform=iOS Simulator,name=iPad Pro 13-inch (M5)"
xcodebuild test -project H5House.xcodeproj -scheme H5House \
  -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' \
  CODE_SIGNING_ALLOWED=NO -derivedDataPath build/DerivedData
```

Expected: BUILD SUCCEEDED; tests pass

- [ ] **Step 7: Commit**

```bash
git add -A
git status
git commit -m "$(cat <<'EOF'
Scaffold H5House headless XcodeGen project.

Adds project.yml, scripts, config, and a minimal SwiftUI app that builds for simulator.
EOF
)"
```

Do **not** commit `.xcodeproj` or `Config/Local.xcconfig` or `build/`.

---

### Task 2: AppModel + menu / settings / how-to shell

**Files:**
- Create: `H5House/Models/AppModel.swift`, `H5House/Views/MainMenuView.swift`, `H5House/Views/HowToPlayView.swift`, `H5House/Views/SettingsView.swift`, `H5House/Views/PlayContainerView.swift` (placeholder play screen), `H5HouseTests/AppModelTests.swift`
- Modify: `H5House/Views/RootView.swift`, `H5House/H5HouseApp.swift`

**Interfaces:**
- Consumes: `H5HouseApp.displayName`
- Produces:
  - `enum AppScreen { case menu, howToPlay, settings, playing }`
  - `@Observable final class AppModel` with `screen`, `highScore`, `soundEnabled`, `hapticsEnabled`, `lastRunScore`, `isPaused`, `showResults`, methods `startGame()`, `quitToMenu()`, `recordScore(_:)`, persistence via UserDefaults keys `highScore`, `soundEnabled`, `hapticsEnabled`
  - Story subtitle string constant: `AppModel.storyLine = "The blueprint of H5 House is fading. Rebuild it before time runs out."`

- [ ] **Step 1: Write failing AppModel tests**

```swift
import XCTest
@testable import H5House

final class AppModelTests: XCTestCase {
    override func setUp() {
        super.setUp()
        let d = UserDefaults.standard
        d.removeObject(forKey: "highScore")
        d.removeObject(forKey: "soundEnabled")
        d.removeObject(forKey: "hapticsEnabled")
    }

    func testRecordScoreUpdatesHighScore() {
        let model = AppModel()
        model.recordScore(120)
        XCTAssertEqual(model.highScore, 120)
        model.recordScore(50)
        XCTAssertEqual(model.highScore, 120)
        model.recordScore(200)
        XCTAssertEqual(model.highScore, 200)
    }

    func testStartGameSetsPlaying() {
        let model = AppModel()
        model.startGame()
        XCTAssertEqual(model.screen, .playing)
        XCTAssertFalse(model.isPaused)
        XCTAssertFalse(model.showResults)
    }
}
```

- [ ] **Step 2: Run tests — expect FAIL**

```bash
xcodegen generate
xcodebuild test -project H5House.xcodeproj -scheme H5House \
  -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' \
  CODE_SIGNING_ALLOWED=NO -derivedDataPath build/DerivedData \
  -only-testing:H5HouseTests/AppModelTests
```

- [ ] **Step 3: Implement AppModel + views**

Menu buttons: Play, How to Play, Settings. Show high score and `storyLine`. Settings toggles for sound/haptics. How to Play: three short steps (select block, tap to place/remove, match the ghost blueprint before time runs out). PlayContainerView: temporary `Text("Play placeholder")` + Pause button wiring `isPaused` until Task 4.

Inject `@State private var appModel = AppModel()` in `H5HouseApp` and pass via `.environment(appModel)` or hold in RootView.

- [ ] **Step 4: Run tests — expect PASS**; `./scripts/build.sh` succeeds

- [ ] **Step 5: Commit**

```bash
git commit -m "$(cat <<'EOF'
Add AppModel and SwiftUI menu shell.

Menu, how-to, settings, and high-score persistence via UserDefaults.
EOF
)"
```

---

### Task 3: GridModel, Blueprint, ScoreCalculator (pure Swift)

**Files:**
- Create: `H5House/Models/BlockType.swift`, `H5House/Models/GridModel.swift`, `H5House/Models/Blueprint.swift`, `H5House/Models/ScoreCalculator.swift`, `H5HouseTests/GridModelTests.swift`, `H5HouseTests/ScoreCalculatorTests.swift`
- Modify: none (gameplay UI later)

**Interfaces:**
- Consumes: none
- Produces:
  - `enum BlockType: String, CaseIterable, Codable { case dirt, wood, stone, glass }`
  - `struct GridCoord: Hashable { var x: Int; var z: Int; var y: Int }` // x/z ground, y height
  - `struct GridModel` with `width`, `depth`, `maxHeight`, `block(at:)`, `place(_:at:) -> Bool`, `remove(at:) -> BlockType?`, `matches(_ blueprint: Blueprint) -> Bool`, `extraBlockCount(against:) -> Int`
  - `struct Blueprint` with `required: [GridCoord: BlockType]`, static `starterHouse(width:depth:maxHeight:) -> Blueprint` — simple house walls + door gap + roof accents on a ~9×9 plot
  - `struct ScoreCalculator` with `static func score(correctCells:Int, wrongCells:Int, extras:Int, timeRemaining:TimeInterval, timeWeight:Int = 2) -> Int` where score = `correct*10 + Int(timeRemaining)*timeWeight - wrong*5 - extras*2` (floor at 0)

- [ ] **Step 1: Write failing tests**

Cover: place within bounds/stack height; cannot place above empty (must stack on ground or block below); remove; blueprint match; extras count; score formula including floor at 0; `starterHouse` non-empty and has a door gap (at least one missing wall cell on front face).

- [ ] **Step 2: Run — expect FAIL**

- [ ] **Step 3: Implement models to pass**

Default plot: `width=9`, `depth=9`, `maxHeight=4`.

- [ ] **Step 4: Run full unit tests — PASS**

- [ ] **Step 5: Commit**

```bash
git commit -m "$(cat <<'EOF'
Add grid, blueprint, and scoring models.

Pure Swift foundation for the isometric blueprint-race vertical slice.
EOF
)"
```

---

### Task 4: SpriteKit isometric GameScene + play integration

**Files:**
- Create: `H5House/Game/IsometricMath.swift`, `H5House/Game/GameScene.swift`, `H5House/Game/GameSceneBridge.swift`
- Modify: `H5House/Views/PlayContainerView.swift`, `H5House/Models/AppModel.swift` (session end hooks if needed)

**Interfaces:**
- Consumes: `GridModel`, `Blueprint`, `BlockType`, `ScoreCalculator`, `AppModel`
- Produces:
  - `IsometricMath.project(x:y:z:tileWidth:tileHeight:) -> CGPoint`
  - `GameScene`: renders iso ground + blocks + ghost blueprint (semi-transparent); tap to place/remove; selected block + build/dig mode; pan via drag; calls bridge on score/timer tick / win / lose
  - `GameSceneBridge` (`@Observable` or callback struct): `score`, `timeRemaining`, `selectedBlock`, `isDigMode`, `onFinished(won:score:)`
  - Default challenge timer: **90 seconds**
  - Soft-penalize extras via `ScoreCalculator`

- [ ] **Step 1: Write a focused math unit test**

`IsometricMathTests`: projecting `(0,0,0)` and `(1,0,0)` yields expected offsets (document expected formula in test: `screenX = (x - z) * tileW/2`, `screenY = (x + z) * tileH/2 - y * tileH`).

- [ ] **Step 2: Run — expect FAIL**

- [ ] **Step 3: Implement IsometricMath + GameScene + bridge**

Programmatic block colors (dirt brown, wood tan, stone gray, glass light blue). Ghost = outline/wire of required cells. HUD remains SwiftUI in PlayContainerView (timer, score, palette, dig toggle, pause).

On win (`grid.matches(blueprint)`) or timer 0: compute score with wrong/extras, call `appModel.recordScore`, set `showResults`.

- [ ] **Step 4: Wire PlayContainerView with `SpriteView(scene:)`**, pause overlay, results overlay stubs if not yet polished

- [ ] **Step 5: `./scripts/build.sh` + unit tests PASS; `./scripts/run-simulator.sh` launches to menu and Play shows iso grid

- [ ] **Step 6: Commit**

```bash
git commit -m "$(cat <<'EOF'
Add SpriteKit isometric builder scene.

Tap to place/remove blocks against a ghost blueprint with live score and timer.
EOF
)"
```

---

### Task 5: Overlays polish, verify simulator, deploy HenrikPad, push GitHub

**Files:**
- Create/Modify: `H5House/Views/PauseOverlay.swift`, `H5House/Views/ResultsOverlay.swift`, polish HUD copy, ensure haptics honor `hapticsEnabled`
- Modify: README how-to-play for the slice
- No secrets committed

**Interfaces:**
- Consumes: full app from Tasks 1–4
- Produces: device-installed app on HenrikPad; public repo `https://github.com/hqkiddo/H5House`

- [ ] **Step 1: Finish Pause (Resume / Quit) and Results (score, high score, Retry / Menu)**

- [ ] **Step 2: Run simulator verification**

```bash
./scripts/run-simulator.sh
```

Confirm menu → play → place blocks → pause works.

- [ ] **Step 3: Deploy to HenrikPad**

```bash
./scripts/deploy-ios.sh 90399430-2287-5009-999A-220FD1223C84
```

If trust prompt needed, note it for the user.

- [ ] **Step 4: Commit polish**

```bash
git commit -m "$(cat <<'EOF'
Polish pause/results overlays and ready device deploy.
EOF
)"
```

- [ ] **Step 5: Push GitHub**

If on feature branch, merge to `main` in worktree workflow OR push branch and also ensure `main` has the app — user asked for `gh repo create H5House --public --source=. --remote=origin --push`. From the worktree/repo root with complete history:

```bash
gh repo create H5House --public --source=. --remote=origin --push
```

If `origin` already exists, `git push -u origin HEAD` instead. Never force-push.

- [ ] **Step 6: Report** repo URL, how to play, ask next genre/mechanics

---

## Self-review (plan author)

1. **Spec coverage:** Scaffold, shell, grid/blueprint/score, SpriteKit iso, overlays, scripts, deploy, GitHub — covered. Optional Easy/Normal timer skipped (YAGNI).
2. **Placeholders:** None intentional; score formula and timer (90s) fixed.
3. **Types:** `AppScreen`, `AppModel`, `GridModel`, `Blueprint`, `ScoreCalculator`, `GameSceneBridge` names consistent across tasks.
