import XCTest
@testable import H5House

final class ScoreCalculatorTests: XCTestCase {
    func testScoreFormulaWithDefaultTimeWeight() {
        let score = ScoreCalculator.score(
            correctCells: 10,
            wrongCells: 2,
            extras: 1,
            timeRemaining: 30
        )
        // 10*10 + 30*2 - 2*5 - 1*2 = 100 + 60 - 10 - 2 = 148
        XCTAssertEqual(score, 148)
    }

    func testScoreFormulaWithCustomTimeWeight() {
        let score = ScoreCalculator.score(
            correctCells: 5,
            wrongCells: 0,
            extras: 0,
            timeRemaining: 10,
            timeWeight: 5
        )
        // 5*10 + 10*5 - 0 - 0 = 100
        XCTAssertEqual(score, 100)
    }

    func testScoreFloorsAtZero() {
        let score = ScoreCalculator.score(
            correctCells: 0,
            wrongCells: 20,
            extras: 20,
            timeRemaining: 0
        )
        // 0 - 100 - 40 = -140 -> floored to 0
        XCTAssertEqual(score, 0)
    }

    func testScoreWithZeroTimeRemaining() {
        let score = ScoreCalculator.score(
            correctCells: 3,
            wrongCells: 1,
            extras: 0,
            timeRemaining: 0
        )
        // 3*10 + 0 - 5 - 0 = 25
        XCTAssertEqual(score, 25)
    }

    func testScoreTruncatesFractionalTimeRemaining() {
        let score = ScoreCalculator.score(
            correctCells: 0,
            wrongCells: 0,
            extras: 0,
            timeRemaining: 9.9
        )
        // Int(9.9) = 9, 9*2 = 18
        XCTAssertEqual(score, 18)
    }
}
