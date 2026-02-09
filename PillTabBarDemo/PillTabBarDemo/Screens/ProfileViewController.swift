//
//  ProfileViewController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

final class ProfileViewController: BaseDemoViewController {

    // MARK: - Construction
    
    init(actions: DemoActions) {
        super.init(
            title: "Profile",
            actions: actions,
            gradient: (UIColor.systemGreen, UIColor.systemTeal)
        )
    }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        addHeader("Profile")
        addSpacing(8)
        addBody("This is a regular screen inside a UINavigationController, to show that your tab bar controller plays nicely with navigation stacks")
        addSpacing(8)
        
        addButton("Push a details screen") { [weak self] in
            let details = UIViewController()
            details.view.backgroundColor = UIColor.systemBackground
            details.title = "Details"
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = "Pushed controller. Tab bar should remain visible (unless hidden manually)."
            label.numberOfLines = 0
            details.view.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: details.view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
                label.trailingAnchor.constraint(equalTo: details.view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
                label.topAnchor.constraint(equalTo: details.view.safeAreaLayoutGuide.topAnchor, constant: 16)
            ])
            self?.navigationController?.pushViewController(details, animated: true)
        }

        addButton("Toggle Tab Bar") { [weak self] in
            self?.actions?.toggleTabBarVisibility()
        }
    }
}
