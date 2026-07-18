import Foundation
import Observation

enum AppScreen {
    case menu
    case howToPlay
    case settings
    case playing
}

@Observable
final class AppModel {
    static let storyLine = "The blueprint of H5 House is fading. Rebuild it before time runs out."

    private enum DefaultsKey {
        static let highScore = "highScore"
        static let soundEnabled = "soundEnabled"
        static let hapticsEnabled = "hapticsEnabled"
    }

    private let defaults: UserDefaults

    var screen: AppScreen = .menu
    var lastRunScore: Int = 0
    var lastRunWon: Bool = false
    var lastRunIsNewHighScore: Bool = false
    var isPaused: Bool = false
    var showResults: Bool = false
    /// Bumped on every `startGame()` call so SwiftUI recreates the play
    /// view's `@State` (fresh `GameScene`/`GameSceneBridge`) even when
    /// retrying from `.playing` back into `.playing`.
    var roundID: Int = 0

    var highScore: Int {
        didSet { defaults.set(highScore, forKey: DefaultsKey.highScore) }
    }

    var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: DefaultsKey.soundEnabled) }
    }

    var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: DefaultsKey.hapticsEnabled) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.highScore = defaults.integer(forKey: DefaultsKey.highScore)
        self.soundEnabled = defaults.object(forKey: DefaultsKey.soundEnabled) as? Bool ?? true
        self.hapticsEnabled = defaults.object(forKey: DefaultsKey.hapticsEnabled) as? Bool ?? true
    }

    func startGame() {
        isPaused = false
        showResults = false
        roundID += 1
        screen = .playing
    }

    func quitToMenu() {
        isPaused = false
        showResults = false
        screen = .menu
    }

    func recordScore(_ score: Int, won: Bool = false) {
        lastRunScore = score
        lastRunWon = won
        lastRunIsNewHighScore = won && score > 0 && score > highScore
        if score > highScore {
            highScore = score
        }
    }
}
