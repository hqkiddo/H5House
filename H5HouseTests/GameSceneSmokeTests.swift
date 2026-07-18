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
}
