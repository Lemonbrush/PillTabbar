//
//  HomeViewController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

final class HomeViewController: BaseDemoViewController {

    // MARK: - Construction
    
    init(actions: DemoActions) {
        super.init(
            title: "Home",
            actions: actions,
            gradient: (UIColor.systemPurple, UIColor.systemBlue)
        )
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader("PillTabBarKit demo")
        
        addSpacing(8)
        
        addBody("""
        This demo shows how a custom pill-style tab bar behaves in a real app.
        Try switching tabs, toggling themes, and showing or hiding the tab bar.
        Notice how badges and animations update smoothly, and how the Chat tab
        appears only when the user is logged in.
        """)
        
        addSpacing(8)
        
        addButton(actions?.isAuthorizedForDemo == true ? "Logout" : "Login") { [weak self] in
            guard let self, let actions = self.actions else {
                return
            }
            actions.setAuthorized(!actions.isAuthorizedForDemo)
        }

        addButton("Toggle Tab Bar") { [weak self] in
            self?.actions?.toggleTabBarVisibility()
        }

        addButton("Switch Theme") { [weak self] in
            self?.actions?.switchTheme()
        }

        addButton("Select Explore") { [weak self] in
            self?.actions?.select(.explore)
        }

        addButton("Select Chat") { [weak self] in
            self?.actions?.select(.chat)
        }

        addButton("Simulate New Chat Message") { [weak self] in
            self?.actions?.simulateChatMessage()
        }

        addButton("Clear Chat Badge") { [weak self] in
            self?.actions?.clearChatBadge()
        }
    }
}
