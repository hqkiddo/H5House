import SwiftUI

@main
struct H5HouseApp: App {
    static let displayName = "H5House"

    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView(appModel: appModel)
                .environment(appModel)
        }
    }
}
