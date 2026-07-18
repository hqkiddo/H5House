import Foundation

struct ScoreCalculator {
    /// Counts correct, wrong-type, and extra placements against a blueprint.
    /// Missing required cells are not counted as wrong — only mismatched types are.
    static func placementStats(grid: GridModel, blueprint: Blueprint) -> (correct: Int, wrong: Int, extras: Int) {
        var correct = 0
        var wrong = 0
        for (coord, type) in blueprint.required {
            guard let placed = grid.block(at: coord) else { continue }
            if placed == type {
                correct += 1
            } else {
                wrong += 1
            }
        }
        let extras = grid.extraBlockCount(against: blueprint)
        return (correct, wrong, extras)
    }

    static func score(
        correctCells: Int,
        wrongCells: Int,
        extras: Int,
        timeRemaining: TimeInterval,
        timeWeight: Int = 2
    ) -> Int {
        let raw = correctCells * 10
            + Int(timeRemaining) * timeWeight
            - wrongCells * 5
            - extras * 2
        return max(0, raw)
    }
}
