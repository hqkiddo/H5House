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

    func testStartGameBumpsRoundIDEachTime() {
        let model = AppModel()
        let initial = model.roundID
        model.startGame()
        XCTAssertEqual(model.roundID, initial + 1)
        model.startGame()
        XCTAssertEqual(model.roundID, initial + 2)
    }

    func testRecordScoreTracksWonFlag() {
        let model = AppModel()
        model.recordScore(80, won: false)
        XCTAssertFalse(model.lastRunWon)
        model.recordScore(150, won: true)
        XCTAssertTrue(model.lastRunWon)
    }

    func testRecordScoreSetsNewHighScoreFlagBeforeUpdatingHighScore() {
        let model = AppModel()
        model.recordScore(100, won: true)
        XCTAssertTrue(model.lastRunIsNewHighScore)

        model.recordScore(100, won: true)
        XCTAssertFalse(model.lastRunIsNewHighScore)

        model.recordScore(150, won: true)
        XCTAssertTrue(model.lastRunIsNewHighScore)
        XCTAssertEqual(model.highScore, 150)
    }
}
