import SwiftUI

/// Full-screen overlay shown when a run ends, either by matching the
/// blueprint or by running out of time.
struct ResultsOverlay: View {
    let won: Bool
    let score: Int
    let highScore: Int
    let onRetry: () -> Void
    let onQuit: () -> Void

    private var isNewHighScore: Bool { won && score > 0 && score >= highScore }

    var body: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()

            VStack(spacing: 16) {
                Text(won ? "House Complete!" : "Time's Up!")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text(won
                     ? "You matched the blueprint before the clock ran out."
                     : "The blueprint faded before you could finish it.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 24)

                VStack(spacing: 6) {
                    Text("Score: \(score)")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text(isNewHighScore ? "New High Score!" : "High Score: \(highScore)")
                        .font(.headline)
                        .foregroundStyle(isNewHighScore ? .yellow : .white.opacity(0.85))
                }
                .padding(.vertical, 4)

                VStack(spacing: 12) {
                    OverlayButton(title: "Retry", action: onRetry)
                    OverlayButton(title: "Quit to Menu", action: onQuit)
                }
            }
            .padding(24)
        }
        .transition(.opacity)
    }
}

#Preview {
    ResultsOverlay(won: true, score: 420, highScore: 420, onRetry: {}, onQuit: {})
}
