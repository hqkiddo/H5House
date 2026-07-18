import Foundation

struct ScoreCalculator {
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
