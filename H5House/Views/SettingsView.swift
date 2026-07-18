import SwiftUI

struct SettingsView: View {
    @Bindable var appModel: AppModel

    var body: some View {
        ZStack {
            Color(red: 0.078, green: 0.722, blue: 0.922)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Settings")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                VStack(spacing: 0) {
                    Toggle("Sound", isOn: $appModel.soundEnabled)
                        .padding()
                    Divider().background(Color.white.opacity(0.3))
                    Toggle("Haptics", isOn: $appModel.hapticsEnabled)
                        .padding()
                }
                .tint(.white)
                .foregroundStyle(.white)
                .background(Color.black.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)

                Button {
                    appModel.screen = .menu
                } label: {
                    Text("Back")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: 200)
                        .padding(.vertical, 14)
                        .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
    }
}

#Preview {
    SettingsView(appModel: AppModel())
}
