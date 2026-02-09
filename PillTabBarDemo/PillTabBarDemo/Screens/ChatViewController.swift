//
//  ChatViewController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

final class ChatViewController: BaseDemoViewController {

    // MARK: - Construction
    
    init(actions: DemoActions) {
        super.init(
            title: "Chat",
            actions: actions,
            gradient: (UIColor.systemIndigo, UIColor.systemTeal)
        )
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader("Chat")
        addSpacing(8)
        addBody("Try tapping the Chat tab while logged out: the delegate will block the navigation. When logged in, this tab exists and badges can be updated.")
        addSpacing(8)

        addButton("Simulate New Message") { [weak self] in
            self?.actions?.simulateChatMessage()
        }
        addButton("Clear Badge") { [weak self] in
            self?.actions?.clearChatBadge()
        }
        addButton("Logout") { [weak self] in
            self?.actions?.setAuthorized(false)
        }
    }
}
