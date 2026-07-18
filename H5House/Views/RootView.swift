import SwiftUI

struct RootView: View {
    var body: some View {
        ZStack {
            Color(red: 0.078, green: 0.722, blue: 0.922)
                .ignoresSafeArea()
            Text("H5House")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    RootView()
}
