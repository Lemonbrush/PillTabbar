import UIKit

/// Styling for `PillTabBarController`.
public struct PillTabBarTheme: Equatable {

    public struct Colors: Equatable {
        public var backgroundTint: UIColor
        public var pill: UIColor
        public var selectedForeground: UIColor
        public var unselectedForeground: UIColor
        public var shadow: UIColor
        public var badgeBackground: UIColor
        public var badgeForeground: UIColor

        public init(
            backgroundTint: UIColor,
            pill: UIColor,
            selectedForeground: UIColor,
            unselectedForeground: UIColor,
            shadow: UIColor,
            badgeBackground: UIColor,
            badgeForeground: UIColor
        ) {
            self.backgroundTint = backgroundTint
            self.pill = pill
            self.selectedForeground = selectedForeground
            self.unselectedForeground = unselectedForeground
            self.shadow = shadow
            self.badgeBackground = badgeBackground
            self.badgeForeground = badgeForeground
        }
    }

    public struct Metrics: Equatable {
        /// Distance from the bottom safe-area edge to the tab bar.
        public var bottomInset: CGFloat
        /// Leading/trailing inset from the safe-area edges.
        public var horizontalInset: CGFloat
        /// Fixed height of the pill bar.
        public var height: CGFloat
        /// Blur style behind the bar.
        public var blurStyle: UIBlurEffect.Style
        /// Font used for tab titles.
        public var titleFont: UIFont
        /// Animation settings for indicator + layout.
        public var animationDuration: TimeInterval
        public var animationDamping: CGFloat
        public var animationVelocity: CGFloat

        public init(
            bottomInset: CGFloat = 0,
            horizontalInset: CGFloat = 16,
            height: CGFloat = 56,
            blurStyle: UIBlurEffect.Style = .systemChromeMaterial,
            titleFont: UIFont = .systemFont(ofSize: 13, weight: .semibold),
            animationDuration: TimeInterval = 0.35,
            animationDamping: CGFloat = 0.86,
            animationVelocity: CGFloat = 0.7
        ) {
            self.bottomInset = bottomInset
            self.horizontalInset = horizontalInset
            self.height = height
            self.blurStyle = blurStyle
            self.titleFont = titleFont
            self.animationDuration = animationDuration
            self.animationDamping = animationDamping
            self.animationVelocity = animationVelocity
        }

        // Backwards compatibility shims
        @available(*, deprecated, renamed: "bottomInset")
        public var tabBarBottomSpace: CGFloat {
            get { bottomInset }
            set { bottomInset = newValue }
        }
    }

    public var colors: Colors
    public var metrics: Metrics

    public init(colors: Colors, metrics: Metrics = .init()) {
        self.colors = colors
        self.metrics = metrics
    }
}

public extension PillTabBarTheme {
    /// Default theme matching iOS system look.
    static var `default`: PillTabBarTheme {
        PillTabBarTheme(
            colors: .init(
                backgroundTint: UIColor.systemBackground.withAlphaComponent(0.78),
                pill: UIColor(red: 0.35, green: 0.38, blue: 1.00, alpha: 1),
                selectedForeground: .white,
                unselectedForeground: UIColor.label.withAlphaComponent(0.55),
                shadow: UIColor.black.withAlphaComponent(0.18),
                badgeBackground: .systemOrange,
                badgeForeground: .white
            ),
            metrics: .init()
        )
    }

    /// Backwards compatibility with earlier naming.
    @available(*, deprecated, renamed: "default")
    static var defaultTheme: PillTabBarTheme { .default }
}
