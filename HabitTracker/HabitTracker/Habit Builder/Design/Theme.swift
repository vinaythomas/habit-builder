import SwiftUI

/// Design system theme with colors, typography, and styling constants
enum Theme {
    // MARK: - Colors

    enum Colors {
        /// Primary accent color - Orange (#FF5722)
        static let accentOrange = Color(red: 1.0, green: 0.341, blue: 0.133)

        /// Background colors that adapt to light/dark mode
        static let appBackground = Color(red: 0.95, green: 0.95, blue: 0.97)
        static let cardBackground = Color.white
        static let secondaryBackground = Color(red: 0.9, green: 0.9, blue: 0.92)

        /// Text colors that adapt to light/dark mode
        static let primaryText = Color.primary
        static let secondaryText = Color.secondary

        /// State colors
        static let disabledGray = Color.gray.opacity(0.3)
        static let lightGray = Color.gray.opacity(0.2)
        static let shadowColor = Color.black.opacity(0.05)
    }

    // MARK: - Accent Color Variations

    enum AccentColors {
        /// Primary orange accent
        static let primary = Color(red: 1.0, green: 0.341, blue: 0.133)

        /// Light tint for backgrounds
        static let light = Color(red: 1.0, green: 0.341, blue: 0.133).opacity(0.15)

        /// Medium opacity for disabled states
        static let medium = Color(red: 1.0, green: 0.341, blue: 0.133).opacity(0.6)

        /// Darker shade for pressed states
        static let dark = Color(red: 0.9, green: 0.3, blue: 0.1)
    }

    // MARK: - Background Treatments

    enum Backgrounds {
        /// Subtle gradient for empty state
        static let emptyStateGradient = LinearGradient(
            colors: [
                Color.gray.opacity(0.02),
                Color.gray.opacity(0.05)
            ],
            startPoint: .top,
            endPoint: .bottom
        )

        /// Completion counter background
        static let counterBackground = Color.gray.opacity(0.06)

        /// Date navigation subtle background
        static let dateNavBackground = Color.gray.opacity(0.03)
    }

    // MARK: - Typography (Enhanced)

    enum Typography {
        // Display
        static let display = Font.system(size: 34, weight: .bold, design: .rounded)

        // Titles
        static let title = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let title2 = Font.system(size: 20, weight: .semibold, design: .rounded)

        // Body
        static let body = Font.system(size: 17, weight: .regular, design: .default)
        static let bodyMedium = Font.system(size: 17, weight: .medium, design: .default)
        static let bodySemibold = Font.system(size: 17, weight: .semibold, design: .default)

        // Supporting
        static let callout = Font.system(size: 16, weight: .regular, design: .default)
        static let subheadline = Font.system(size: 15, weight: .medium, design: .default)
        static let footnote = Font.system(size: 13, weight: .regular, design: .default)
        static let caption = Font.system(size: 12, weight: .regular, design: .default)
        static let caption2 = Font.system(size: 11, weight: .medium, design: .default)

        // Legacy (for backwards compatibility)
        static let headline = Font.headline
        static let button = Font.system(size: 17, weight: .medium, design: .default)
    }

    // MARK: - Spacing (Refined)

    enum Spacing {
        static let xxxs: CGFloat = 4   // Micro spacing
        static let xxs: CGFloat = 6    // Tight spacing
        static let xs: CGFloat = 8     // Small
        static let sm: CGFloat = 12    // Medium-small
        static let md: CGFloat = 16    // Standard (most common)
        static let lg: CGFloat = 20    // Large
        static let xl: CGFloat = 24    // Extra large
        static let xxl: CGFloat = 32   // Section spacing
        static let xxxl: CGFloat = 48  // Major section spacing

        // Legacy aliases
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let standard: CGFloat = 16
        static let large: CGFloat = 24
        static let extraLarge: CGFloat = 32
    }

    // MARK: - Corner Radius (Enhanced)

    enum CornerRadius {
        static let xs: CGFloat = 6     // Small elements
        static let sm: CGFloat = 8     // Buttons, small cards
        static let md: CGFloat = 12    // Cards (standard)
        static let lg: CGFloat = 16    // Modals, sheets
        static let xl: CGFloat = 20    // Large containers
        static let pill: CGFloat = 999 // Fully rounded

        // Legacy aliases
        static let small: CGFloat = 8
        static let standard: CGFloat = 12
        static let large: CGFloat = 16
    }

    // MARK: - Elevation System

    enum Elevation {
        /// Resting elevation for cards
        static func resting() -> some View {
            EmptyView()
                .shadow(
                    color: Color.black.opacity(0.06),
                    radius: 3,
                    x: 0,
                    y: 2
                )
        }

        /// Raised elevation for pressed/hover states
        static func raised() -> some View {
            EmptyView()
                .shadow(
                    color: Color.black.opacity(0.08),
                    radius: 6,
                    x: 0,
                    y: 3
                )
        }

        /// Floating elevation for modals and overlays
        static func floating() -> some View {
            EmptyView()
                .shadow(
                    color: Color.black.opacity(0.12),
                    radius: 12,
                    x: 0,
                    y: 6
                )
        }
    }

    // MARK: - Shadows (Legacy)

    static func cardShadow() -> some View {
        Elevation.resting()
    }

    // MARK: - Animation Presets

    enum Animations {
        /// Default spring for user-triggered actions
        static let defaultSpring = Animation.spring(response: 0.35, dampingFraction: 0.7)

        /// Quick feedback for button presses
        static let quickFeedback = Animation.spring(response: 0.25, dampingFraction: 0.6)

        /// Smooth state changes
        static let smoothTransition = Animation.easeInOut(duration: 0.25)

        /// Bouncy effect for completions
        static let bouncy = Animation.spring(response: 0.4, dampingFraction: 0.65)
    }
}
