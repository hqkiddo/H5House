# H5House Bootstrap — Design

**Date:** 2026-07-18  
**Status:** Approved for implementation planning  
**Repo:** `hqkiddo/H5House` (public)  
**Local path:** `/Users/henrik/H5House`

## Goal

Bootstrap a native iOS/iPadOS arcade game **H5House** with the same headless Xcode workflow as H5World (XcodeGen + xcodebuild + scripts), shipping a **tight playable vertical slice**: isometric creative builder with a timed **blueprint race**, then stop and design the fuller game loop with the user.

## Product summary

- **Display name / target:** H5House  
- **Category:** Games / Arcade  
- **Look:** Original blocky / Minecraft-*inspired* isometric art (no Mojang assets, names, or trademarks)  
- **Story framing (light):** “The blueprint of H5 House is fading. Rebuild it before time runs out.”  
- **Core v0 loop:** Place/remove blocks on a small isometric plot to match a ghost blueprint before the timer ends; score + high score

## Non-goals (bootstrap)

- Networking, Game Center, IAP, ads  
- Infinite world, crafting trees, mobs, multiplayer  
- True 3D voxel engine (SceneKit/RealityKit)  
- Opening Xcode.app for routine work  
- Copying photo/journal features from H5World

## Approach

**Chosen:** SwiftUI app shell + SpriteKit isometric `GameScene`.

| Option | Verdict |
|--------|---------|
| SpriteKit isometric + SwiftUI shell | **Selected** — arcade feel, touch, grows well |
| SwiftUI Canvas only | Rejected — weaker game loop / gestures |
| SceneKit true 3D voxels | Rejected — too heavy for bootstrap |

**Challenge mode:** Blueprint race (ghost outline; match block positions/types before time runs out).

**Presentation:** Isometric “blocky” view (not top-down 2D, not full 3D).

## Architecture

```
H5HouseApp
  └─ RootView (switches on AppModel.screen)
       ├─ MainMenuView
       ├─ HowToPlayView
       ├─ SettingsView
       └─ PlayContainerView
            ├─ SpriteView(GameScene)
            └─ SwiftUI overlays: HUD, Pause, Results
```

- **`AppModel` (`@Observable`):** navigation screen, high score, sound/haptics flags, last run score, pause flag  
- **`GameScene` (SpriteKit):** isometric grid render, input, timer tick, score, blueprint matching  
- **Persistence:** `UserDefaults` for high score + settings  
- **Bundle ID:** `com.h5world.H5House` (`BUNDLE_PREFIX = com.h5world`)  
- **Team (local only):** `DEVELOPMENT_TEAM = YOURTEAMID` in gitignored `Config/Local.xcconfig`

## Gameplay (vertical slice)

### Plot

- Small isometric ground (~9×9), max stack height 3–4  
- Block types: dirt, wood, stone, glass (4)  
- One starter blueprint: simple house (walls, door gap, roof accents)

### Controls

- Tap empty cell → place selected block  
- Tap occupied cell → remove (or explicit Build / Dig toggle)  
- Optional drag-to-pan for the plot  
- Palette UI to select block type  
- Works on iPhone and iPad

### Challenge rules

- Ghost blueprint shows required cell positions and block types  
- Timer counts down  
- **Win:** all blueprint cells correct  
- **Lose:** timer reaches 0 with incomplete blueprint  
- **Score:** correct cells × weight + leftover time bonus − wrong placements  
- Extras outside the blueprint: soft-penalize or ignore (pick one in implementation; default **soft-penalize**)  
- v0 difficulty: one blueprint + fixed timer (Easy/Normal timer in Settings only if trivial to add)

### Screen flow

Main Menu (Play, How to Play, Settings, show high score)  
→ Playing (HUD: timer, score, palette, pause)  
→ Pause (Resume / Quit to menu)  
→ Results (score, new high score?, Retry / Menu)

### Polish (v0)

- Placeholder app icon + launch screen  
- Optional haptic on place/remove / game over  
- No custom audio required beyond optional system/simple toggles

## Data model (v0)

### `BlockType`

`dirt | wood | stone | glass`

### `GridModel`

- `width`, `depth`, `maxHeight`  
- Per-column or per-cell stack of `BlockType?`  
- Parallel **blueprint** target grid (same shape)

### `GameSession` (owned by scene or bridged to SwiftUI)

- `timeRemaining`, `score`, `selectedBlock`, `buildMode` (build/dig)  
- Reports win/lose + final score to `AppModel`

### Settings keys (UserDefaults)

- `highScore` (Int)  
- `soundEnabled` (Bool)  
- `hapticsEnabled` (Bool)

## Project / tooling (mirror H5World)

```
H5House/
├── project.yml
├── Config/
│   ├── Local.xcconfig.example
│   └── Local.xcconfig          # gitignored; pre-filled on this Mac
├── H5House/                    # Swift sources + Assets
├── H5HouseTests/               # minimal smoke tests optional
├── scripts/
│   ├── build.sh
│   ├── run-simulator.sh
│   └── deploy-ios.sh
├── AGENTS.md
├── README.md
├── LICENSE                     # MIT
└── .gitignore
```

### Conventions

- Swift 6, iOS 18.0+, `TARGETED_DEVICE_FAMILY = 1,2`  
- `project.yml` is source of truth — commit yml, **not** `.xcodeproj`  
- Simulator builds: `CODE_SIGNING_ALLOWED=NO`  
- Device deploy: `-destination "id=$UDID" -allowProvisioningUpdates`, then `xcrun devicectl device install app`  
  (**Do not** archive with `generic/platform=iOS` for first-time device installs)

### Scripts

| Script | Behavior |
|--------|----------|
| `./scripts/build.sh` | `xcodegen generate` + unsigned simulator compile |
| `./scripts/run-simulator.sh` | Build + launch on `iPad Pro 13-inch (M5)` (default) |
| `./scripts/deploy-ios.sh <UDID>` | Signed device build + `devicectl` install |

## Verification checklist

1. `xcodegen` available via Homebrew  
2. `xcodegen generate`  
3. `./scripts/build.sh` against available iPad simulator  
4. `./scripts/run-simulator.sh` — lands on menu; Play starts blueprint race  
5. Initial git commit + `gh repo create H5House --public --source=. --remote=origin --push`  
6. Report repo URL, how to play the slice, ask what genre/mechanics to grow next

## Build order

| Step | Deliverable |
|------|-------------|
| 1 | Repo scaffold: yml, config, scripts, gitignore, LICENSE, README, AGENTS.md |
| 2 | SwiftUI shell: menu, how-to, settings, play container + `AppModel` |
| 3 | SpriteKit isometric grid + place/remove + palette |
| 4 | Blueprint ghost, timer, scoring, pause/results, high score |
| 5 | Assets polish (icon, launch), verify simulator, push GitHub |

## Open decisions resolved

| Topic | Decision |
|-------|----------|
| Genre for v0 | Creative builder |
| Camera | Isometric |
| Challenge | Blueprint race |
| Engine | SpriteKit + SwiftUI shell |
| Bundle style | `com.h5world.H5House` |

## After bootstrap

Stop and collaborate on the real long-term arcade genre / mechanics expansion (survival dig, adventure vignette, etc.) without treating the blueprint race as the final game identity.
