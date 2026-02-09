//
//  DemoTab.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit
import PillTabBar

enum DemoTab: String, CaseIterable, Hashable, PillTab {
    case home
    case explore
    case chat
    case profile
    case settings
    case cart
    
    var title: String {
        switch self {
        case .home: return "Home"
        case .explore: return "Explore"
        case .chat: return "Chat"
        case .profile: return "Profile"
        case .settings: return "Settings"
        case .cart: return "Cart"
        }
    }
    
    var unselectedIconName: String {
        switch self {
        case .home: return "house"
        case .explore: return "safari"
        case .chat: return "message"
        case .profile: return "person.crop.circle"
        case .settings: return "gearshape"
        case .cart: return "cart"
        }
    }
    
    var selectedIconName: String {
        switch self {
        case .home: return "house.fill"
        case .explore: return "safari.fill"
        case .chat: return "message.fill"
        case .profile: return "person.crop.circle.fill"
        case .settings: return "gearshape.fill"
        case .cart: return "cart.fill"
        }
    }
}

extension DemoTab {
    private var symbolConfig: UIImage.SymbolConfiguration {
        UIImage.SymbolConfiguration(
            pointSize: 18,
            weight: .semibold,
            scale: .medium
        )
    }

    func getSelectedIcon() -> UIImage {
        UIImage(
            systemName: selectedIconName,
            withConfiguration: symbolConfig
        ) ?? UIImage()
    }

    func getUnselectedIcon() -> UIImage {
        UIImage(
            systemName: unselectedIconName,
            withConfiguration: symbolConfig
        ) ?? UIImage()
    }
}
