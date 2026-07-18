import SwiftUI

struct HowToPlayView: View {
    let appModel: AppModel

    private let steps = [
        "Select a block from the palette.",
        "Tap a cell to place it, tap again to remove it.",
        "Match the ghost blueprint before time runs out."
    ]

    var body: some View {
        ZStack {
            Color(red: 0.078, green: 0.722, blue: 0.922)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("How to Play")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 28, height: 28)
                                .background(Color.black.opacity(0.3), in: Circle())
                            Text(step)
                                .font(.body)
                                .foregroundStyle(.white)
                        }
                    }
                }
                .padding()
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
    HowToPlayView(appModel: AppModel())
}
