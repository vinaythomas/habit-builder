import SwiftUI

/// Design system theme with colors, typography, and styling constants
enum Theme {
    // MARK: - Colors

    enum Colors {
        /// Primary accent color - Orange (#FF5722)
        static let accentOrange = Color(red: 1.0, green: 0.341, blue: 0.133)

        /// Background colors that adapt to light/dark mode
        static let appBackground = Color(uiColor: .systemGroupedBackground)
        static let cardBackground = Color(uiColor: .systemBackground)
        static let secondaryBackground = Color(uiColor: .secondarySystemBackground)

        /// Text colors that adapt to light/dark mode
        static let primaryText = Color.primary
        static let secondaryText = Color.secondary

        /// State colors
        static let disabledGray = Color.gray.opacity(0.3)
        static let lightGray = Color.gray.opacity(0.2)
        static let shadowColor = Color.black.opacity(0.05)
    }

    // MARK: - Typography

    enum Typography {
        /// App title font
        static let title = Font.title2.weight(.bold)

        /// Section headers and date display
        static let headline = Font.headline

        /// Habit names and body text
        static let body = Font.body

        /// Character counts and timestamps
        static let caption = Font.caption

        /// Button text
        static let button = Font.body.weight(.medium)
    }

    // MARK: - Spacing

    enum Spacing {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let standard: CGFloat = 16
        static let large: CGFloat = 24
        static let extraLarge: CGFloat = 32
    }

    // MARK: - Corner Radius

    enum CornerRadius {
        static let small: CGFloat = 8
        static let standard: CGFloat = 12
        static let large: CGFloat = 16
    }

    // MARK: - Shadows

    static func cardShadow() -> some View {
        EmptyView()
            .shadow(
                color: Colors.shadowColor,
                radius: Constants.shadowRadius,
                x: 0,
                y: 1
            )
    }
}
