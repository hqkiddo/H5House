import SwiftUI

/// Temporary placeholder for the SpriteKit isometric builder, wired up in Task 4.
struct PlayContainerView: View {
    let appModel: AppModel

    var body: some View {
        ZStack {
            Color(red: 0.078, green: 0.722, blue: 0.922)
                .ignoresSafeArea()

            Text("Play placeholder")
                .font(.title.bold())
                .foregroundStyle(.white)

            VStack {
                HStack {
                    Spacer()
                    Button {
                        appModel.isPaused.toggle()
                    } label: {
                        Image(systemName: appModel.isPaused ? "play.fill" : "pause.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Color.black.opacity(0.3), in: Circle())
                    }
                    .padding()
                }
                Spacer()
            }

            if appModel.isPaused {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                VStack(spacing: 16) {
                    Text("Paused")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    Button {
                        appModel.isPaused = false
                    } label: {
                        Text("Resume")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .frame(maxWidth: 220)
                            .padding(.vertical, 14)
                            .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                    }
                    Button {
                        appModel.quitToMenu()
                    } label: {
                        Text("Quit to Menu")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .frame(maxWidth: 220)
                            .padding(.vertical, 14)
                            .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
    }
}

#Preview {
    PlayContainerView(appModel: AppModel())
}
