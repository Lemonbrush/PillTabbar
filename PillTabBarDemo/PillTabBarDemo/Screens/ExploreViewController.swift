//
//  ExploreViewController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

final class ExploreViewController: BaseDemoViewController {

    // MARK: - Construction
    
    init(actions: DemoActions) {
        super.init(
            title: "Explore",
            actions: actions,
            gradient: (UIColor.systemOrange, UIColor.systemPink)
        )
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader("Explore")
        addSpacing(8)
        addBody("Use this screen to test long titles & truncation behavior")
        addSpacing(8)

        addButton("Set a big badge on Chat") { [weak self] in
            for _ in 0 ..< 110 {
                self?.actions?.simulateChatMessage()
            }
        }

        addButton("Toggle Tab Bar") { [weak self] in
            self?.actions?.toggleTabBarVisibility()
        }

        addButton("Go to Settings") { [weak self] in
            self?.actions?.select(.settings)
        }
    }
}
