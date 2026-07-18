import SwiftUI

struct MainMenuView: View {
    let appModel: AppModel

    var body: some View {
        ZStack {
            Color(red: 0.078, green: 0.722, blue: 0.922)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("H5House")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    Text(AppModel.storyLine)
                        .font(.callout)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.85))
                        .padding(.horizontal, 32)
                }

                Text("High Score: \(appModel.highScore)")
                    .font(.headline)
                    .foregroundStyle(.white)

                VStack(spacing: 16) {
                    MenuButton(title: "Play") {
                        appModel.startGame()
                    }
                    MenuButton(title: "How to Play") {
                        appModel.screen = .howToPlay
                    }
                    MenuButton(title: "Settings") {
                        appModel.screen = .settings
                    }
                }
                .padding(.top, 8)
            }
            .padding()
        }
    }
}

private struct MenuButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: 260)
                .padding(.vertical, 14)
                .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    MainMenuView(appModel: AppModel())
}
