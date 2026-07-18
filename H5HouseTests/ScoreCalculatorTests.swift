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

    func testPlacementStatsCountsWrongTypeButNotMissingCells() {
        let blueprint = Blueprint(required: [
            GridCoord(x: 0, z: 0, y: 0): .wood,
            GridCoord(x: 1, z: 0, y: 0): .stone,
            GridCoord(x: 2, z: 0, y: 0): .glass,
        ])
        var grid = GridModel()
        XCTAssertTrue(grid.place(.wood, at: GridCoord(x: 0, z: 0, y: 0)))
        XCTAssertTrue(grid.place(.wood, at: GridCoord(x: 1, z: 0, y: 0))) // wrong type
        // x:2 left empty (missing, not wrong)
        XCTAssertTrue(grid.place(.dirt, at: GridCoord(x: 5, z: 5, y: 0))) // extra

        let stats = ScoreCalculator.placementStats(grid: grid, blueprint: blueprint)
        XCTAssertEqual(stats.correct, 1)
        XCTAssertEqual(stats.wrong, 1)
        XCTAssertEqual(stats.extras, 1)
    }

    func testPlacementStatsEmptyGridHasNoWrongCells() {
        let blueprint = Blueprint(required: [
            GridCoord(x: 0, z: 0, y: 0): .wood,
            GridCoord(x: 1, z: 0, y: 0): .stone,
        ])
        let grid = GridModel()
        let stats = ScoreCalculator.placementStats(grid: grid, blueprint: blueprint)
        XCTAssertEqual(stats.correct, 0)
        XCTAssertEqual(stats.wrong, 0)
        XCTAssertEqual(stats.extras, 0)
    }
}
