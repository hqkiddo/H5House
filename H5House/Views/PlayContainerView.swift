import SpriteKit
import SwiftUI

/// Hosts the SpriteKit isometric builder scene plus its SwiftUI HUD.
struct PlayContainerView: View {
    let appModel: AppModel

    @State private var bridge: GameSceneBridge
    @State private var scene: GameScene

    init(appModel: AppModel) {
        self.appModel = appModel
        let bridge = GameSceneBridge()
        let scene = GameScene(bridge: bridge)
        bridge.onFinished = { won, score in
            appModel.recordScore(score, won: won)
            appModel.showResults = true
        }
        _bridge = State(initialValue: bridge)
        _scene = State(initialValue: scene)
    }

    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()

            VStack {
                topBar
                Spacer()
                palette
            }
            .padding()

            if appModel.isPaused {
                pauseOverlay
            }

            if appModel.showResults {
                resultsOverlay
            }
        }
        .onAppear {
            scene.hapticsEnabled = appModel.hapticsEnabled
            scene.setExternallyPaused(appModel.isPaused)
        }
        .onChange(of: appModel.isPaused) { _, isPaused in
            scene.setExternallyPaused(isPaused)
        }
        .onChange(of: appModel.hapticsEnabled) { _, enabled in
            scene.hapticsEnabled = enabled
        }
    }

    private var topBar: some View {
        HStack {
            HUDBadge(systemImage: "clock.fill", text: timeString)
            HUDBadge(systemImage: "star.fill", text: "\(bridge.score)")

            Spacer()

            Button {
                bridge.isDigMode.toggle()
            } label: {
                Image(systemName: bridge.isDigMode ? "hammer.fill" : "square.and.pencil")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(bridge.isDigMode ? Color.red.opacity(0.55) : Color.black.opacity(0.3), in: Circle())
            }

            Button {
                appModel.isPaused.toggle()
            } label: {
                Image(systemName: appModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(Color.black.opacity(0.3), in: Circle())
            }
        }
    }

    private var timeString: String {
        let total = max(0, Int(bridge.timeRemaining.rounded(.up)))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private var palette: some View {
        HStack(spacing: 12) {
            ForEach(BlockType.allCases, id: \.self) { type in
                Button {
                    bridge.selectedBlock = type
                    bridge.isDigMode = false
                } label: {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(type.color))
                        .frame(width: 44, height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(.white, lineWidth: bridge.selectedBlock == type && !bridge.isDigMode ? 3 : 0)
                        )
                }
            }
        }
        .padding(10)
        .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 16))
    }

    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Paused")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                OverlayButton(title: "Resume") { appModel.isPaused = false }
                OverlayButton(title: "Quit to Menu") { appModel.quitToMenu() }
            }
        }
    }

    private var resultsOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 16) {
                Text(appModel.lastRunWon ? "House Complete!" : "Time's Up!")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("Score: \(appModel.lastRunScore)")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Text("High Score: \(appModel.highScore)")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.85))
                OverlayButton(title: "Play Again") { appModel.startGame() }
                OverlayButton(title: "Quit to Menu") { appModel.quitToMenu() }
            }
        }
    }
}

private struct HUDBadge: View {
    let systemImage: String
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(text).fontWeight(.semibold)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.3), in: Capsule())
    }
}

private struct OverlayButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: 220)
                .padding(.vertical, 14)
                .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    PlayContainerView(appModel: AppModel())
}
