import SwiftUI
import Combine

/// Reusable card container with mymind-inspired styling
struct CardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .background(Theme.Colors.cardBackground)
            .cornerRadius(Constants.cardCornerRadius)
            .shadow(
                color: Theme.Colors.shadowColor,
                radius: Constants.shadowRadius,
                x: 0,
                y: 1
            )
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        CardView {
            Text("Simple Card")
                .padding()
        }

        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Card with Content")
                    .font(.headline)
                Text("This is a sample card with multiple lines of content.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }
    .padding()
    .background(Theme.Colors.appBackground)
}
