import SwiftUI

/// Shared full-width button style used by pause/results overlays.
struct OverlayButton: View {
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
