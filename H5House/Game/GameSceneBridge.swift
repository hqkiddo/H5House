import Foundation
import Observation

/// Observable state shared between `GameScene` (SpriteKit) and the SwiftUI HUD.
@Observable
final class GameSceneBridge {
    var score: Int = 0
    var timeRemaining: TimeInterval = GameSceneBridge.defaultDuration
    var selectedBlock: BlockType = .dirt
    var isDigMode: Bool = false

    /// Called once, when the session ends (win or timer expiry).
    var onFinished: ((Bool, Int) -> Void)?

    static let defaultDuration: TimeInterval = 90
}
