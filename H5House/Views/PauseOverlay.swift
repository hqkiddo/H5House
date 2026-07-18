import SwiftUI

/// Full-screen overlay shown while an active run is paused.
struct PauseOverlay: View {
    let onResume: () -> Void
    let onQuit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Paused")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("The clock is on hold — your blueprint will wait.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 24)

                VStack(spacing: 12) {
                    OverlayButton(title: "Resume", action: onResume)
                    OverlayButton(title: "Quit to Menu", action: onQuit)
                }
                .padding(.top, 8)
            }
            .padding(24)
        }
        .transition(.opacity)
    }
}

#Preview {
    PauseOverlay(onResume: {}, onQuit: {})
}
