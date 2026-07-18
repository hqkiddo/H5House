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
