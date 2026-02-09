//
//  SettingsViewController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

final class SettingsViewController: BaseDemoViewController {

    // MARK: - Construction
    
    init(actions: DemoActions) {
        super.init(
            title: "Settings",
            actions: actions,
            gradient: (UIColor.systemPink, UIColor.systemPurple)
        )
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader("Settings")
        addSpacing(8)
        addBody("Theme switching is done by calling PillTabBarController.configureTheme(_:) and rebuilding tab icon configuration.")
        addSpacing(8)

        addButton("Switch Theme") { [weak self] in
            self?.actions?.switchTheme()
        }
        addButton(actions?.isAuthorizedForDemo == true ? "Logout" : "Login") { [weak self] in
            guard let self, let actions = self.actions else {
                return
            }
            actions.setAuthorized(!actions.isAuthorizedForDemo)
        }
        addButton("Go Home") { [weak self] in
            self?.actions?.select(.home)
        }
    }
}
