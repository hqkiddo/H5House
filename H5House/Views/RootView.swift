import SwiftUI

struct RootView: View {
    let appModel: AppModel

    var body: some View {
        Group {
            switch appModel.screen {
            case .menu:
                MainMenuView(appModel: appModel)
            case .howToPlay:
                HowToPlayView(appModel: appModel)
            case .settings:
                SettingsView(appModel: appModel)
            case .playing:
                PlayContainerView(appModel: appModel)
                    .id(appModel.roundID)
            }
        }
    }
}

#Preview {
    RootView(appModel: AppModel())
}
