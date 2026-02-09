//
//  ThemeMode.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import PillTabBar
import UIKit

enum ThemeMode: CaseIterable {
    case light
    case dark
    case midnight
    case neon
    case forest

    var theme: PillTabBarTheme {
        switch self {
        case .light: return .defaultTheme
        case .dark: return Self.darkTheme
        case .midnight: return Self.midnightIndigo
        case .neon: return Self.neonAccent
        case .forest: return Self.forestGreen
        }
    }

    func next() -> ThemeMode {
        let all = Self.allCases
        let index = all.firstIndex(of: self) ?? 0
        let nextIndex = all.index(after: index)
        return nextIndex < all.endIndex ? all[nextIndex] : all.first!
    }

    // MARK: - Themes

    static let darkTheme = PillTabBarTheme(
        colors: .init(
            backgroundTint: UIColor.white.withAlphaComponent(0.08),
            pill: .white,
            selectedForeground: .black,
            unselectedForeground: UIColor.white.withAlphaComponent(0.70),
            shadow: UIColor.black.withAlphaComponent(0.50),
            badgeBackground: UIColor(red: 1.0, green: 0.37, blue: 0.30, alpha: 1),
            badgeForeground: .white
        ),
        metrics: .init(
            horizontalInset: 8,
            blurStyle: .systemChromeMaterialDark,
            titleFont: .systemFont(ofSize: 13, weight: .semibold)
        )
    )

    static let forestGreen = PillTabBarTheme(
        colors: .init(
            backgroundTint: UIColor.white.withAlphaComponent(0.07),
            pill: UIColor.white.withAlphaComponent(0.6),
            selectedForeground: .black,
            unselectedForeground: UIColor.white.withAlphaComponent(0.65),
            shadow: UIColor.black.withAlphaComponent(0.30),
            badgeBackground: .systemOrange,
            badgeForeground: .white
        ),
        metrics: .init(
            blurStyle: .light,
            titleFont: .systemFont(ofSize: 13, weight: .semibold)
        )
    )

    static let softLight = PillTabBarTheme(
        colors: .init(
            backgroundTint: UIColor.black.withAlphaComponent(0.04),
            pill: .systemBlue,
            selectedForeground: .white,
            unselectedForeground: UIColor.black.withAlphaComponent(0.65),
            shadow: UIColor.black.withAlphaComponent(0.10),
            badgeBackground: .systemRed,
            badgeForeground: .white
        ),
        metrics: .init(
            titleFont: .systemFont(ofSize: 13, weight: .semibold)
        )
    )

    static let neonAccent = PillTabBarTheme(
        colors: .init(
            backgroundTint: .white,
            pill: .systemPink,
            selectedForeground: .white,
            unselectedForeground: UIColor.black.withAlphaComponent(0.40),
            shadow: UIColor.black.withAlphaComponent(0.30),
            badgeBackground: .systemYellow,
            badgeForeground: .black
        ),
        metrics: .init(
            horizontalInset: 8,
            titleFont: .systemFont(ofSize: 13, weight: .bold)
        )
    )

    static let midnightIndigo = PillTabBarTheme(
        colors: .init(
            backgroundTint: UIColor.white.withAlphaComponent(0.06),
            pill: UIColor.white.withAlphaComponent(0.70),
            selectedForeground: .black,
            unselectedForeground: UIColor.white.withAlphaComponent(0.70),
            shadow: UIColor.black.withAlphaComponent(0.45),
            badgeBackground: .systemPink,
            badgeForeground: .white
        ),
        metrics: .init(
            bottomInset: -8,
            titleFont: .systemFont(ofSize: 13, weight: .semibold)
        )
    )
}
