//
//  DemoActions.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

protocol DemoActions: AnyObject {
    var isAuthorizedForDemo: Bool { get }

    func setAuthorized(_ authorized: Bool)
    func toggleTabBarVisibility()
    func switchTheme()

    func select(_ tab: DemoTab)

    func simulateChatMessage()
    func clearChatBadge()
}

extension DemoRootController: DemoActions {
    var isAuthorizedForDemo: Bool { isAuthorized }
}
