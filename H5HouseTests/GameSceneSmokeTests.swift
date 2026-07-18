import SpriteKit
import XCTest
@testable import H5House

/// Exercises scene construction, layout, and pause wiring without needing
/// interactive touch input (covered manually via the simulator).
@MainActor
final class GameSceneSmokeTests: XCTestCase {
    func testScenePresentsWithoutCrashingAndBuildsGroundAndGhosts() {
        let bridge = GameSceneBridge()
        let scene = GameScene(bridge: bridge)
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 800, height: 600))

        view.presentScene(scene)

        XCTAssertFalse(scene.children.isEmpty, "scene should contain the origin/pan/ground/world node hierarchy")
        XCTAssertEqual(bridge.timeRemaining, GameSceneBridge.defaultDuration)
    }

    func testPauseTogglingDoesNotCrash() {
        let bridge = GameSceneBridge()
        let scene = GameScene(bridge: bridge)
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
        view.presentScene(scene)

        scene.setExternallyPaused(true)
        XCTAssertTrue(scene.isPaused)
        scene.setExternallyPaused(false)
        XCTAssertFalse(scene.isPaused)
    }

    func testHapticsFlagIsSettable() {
        let bridge = GameSceneBridge()
        let scene = GameScene(bridge: bridge)
        scene.hapticsEnabled = false
        XCTAssertFalse(scene.hapticsEnabled)
    }

    func testUpdateRecomputesLiveScoreAsTimeDecays() {
        // Empty blueprint isolates the time-bonus term of the score formula,
        // so any decay in `timeRemaining` is directly observable in `bridge.score`.
        let bridge = GameSceneBridge()
        let scene = GameScene(bridge: bridge, blueprint: Blueprint(required: [:]))
        let view = SKView(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
        view.presentScene(scene)

        scene.update(0) // establishes the baseline `lastUpdateTime`; no dt yet.
        scene.update(10) // dt = 10s elapsed
        let scoreAfterFirstTick = bridge.score
        scene.update(40) // dt = 30s more elapsed

        XCTAssertLessThan(bridge.timeRemaining, GameSceneBridge.defaultDuration)
        XCTAssertLessThan(bridge.score, scoreAfterFirstTick, "live score should decay as time runs out")
    }
}
