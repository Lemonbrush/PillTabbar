//
//  DemoRootController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit
import PillTabBar

final class DemoRootController: PillTabBarController<DemoTab>, PillTabBarControllerDelegate {
    
    // MARK: - Properties
    
    var isAuthorized = false
    
    // MARK: - Private properties
    
    private var themeMode: ThemeMode = .light
    private var chatUnread: Int = 0

    // MARK: - Construction
    
    override init() {
        super.init()
        delegate = self
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        applyTheme(mode: .light)
        rebuildTabs(animated: false)
    }

    // MARK: - Functions

    func onTryTabChange(tab: any PillTab, viewController: UIViewController) -> Bool {
        if let demoTab = tab as? DemoTab, demoTab == .chat, isAuthorized == false {
            presentToast(
                title: "Chat is locked",
                message: "Tap 'Login' on any screen to unlock Chat."
            )
            return false
        }
        return true
    }

    func setAuthorized(_ authorized: Bool) {
        isAuthorized = authorized
        if authorized == false {
            chatUnread = 0
            setBadge(nil, for: .chat, animated: true)
            selectTab(.home, requirePermission: false, animated: true)
        }
        rebuildTabs(animated: true)
    }

    func toggleTabBarVisibility() {
        setCustomTabBarHidden(!isCustomTabBarHidden, animated: true)
    }

    func switchTheme() {
        themeMode = themeMode.next()
        applyTheme(mode: themeMode)
        rebuildTabs(animated: false)
    }

    func select(_ tab: DemoTab) {
        if tab == .chat, isAuthorized == false {
            presentToast(title: "Login required", message: "Enable authorization")
            return
        }
        selectTab(tab, requirePermission: true, animated: true)
    }

    func simulateChatMessage() {
        guard isAuthorized else {
            presentToast(title: "Login required", message: "Enable authorization to receive chat messages.")
            return
        }
        chatUnread += 1
        setBadge("\(min(chatUnread, 99))", for: .chat, animated: true)
    }

    func clearChatBadge() {
        chatUnread = 0
        setBadge(nil, for: .chat, animated: true)
    }

    // MARK: - Private functions

    private func rebuildTabs(animated: Bool) {
        let visible: [DemoTab] = {
            if isAuthorized {
                return [.home, .explore, .chat, .cart, .profile, .settings]
            } else {
                return [.home, .explore, .profile, .settings]
            }
        }()
        let tabs: [PillTabBar<DemoTab>] = visible.map { tab in
            let vc = makeScreen(for: tab)
            return PillTabBar(
                id: tab,
                title: tab.title,
                selectedImage: tab.getSelectedIcon(),
                unselectedImage: tab.getUnselectedIcon(),
                navigationController: UINavigationController(rootViewController: vc)
            )
        }

        let initial = selectedTab.flatMap { st in
            visible.contains(st) ? st : nil
        }

        setTabs(tabs, initialSelection: initial ?? .home)
        
        if isAuthorized, chatUnread > 0 {
            setBadge("\(min(chatUnread, 99))", for: .chat, animated: false)
        }
    }

    private func makeScreen(for tab: DemoTab) -> UIViewController {
        switch tab {
        case .home:
            return HomeViewController(actions: self)
        case .explore:
            return ExploreViewController(actions: self)
        case .chat:
            return ChatViewController(actions: self)
        case .profile:
            return ProfileViewController(actions: self)
        case .settings:
            return SettingsViewController(actions: self)
        case .cart:
            return CartViewController(actions: self)
        }
    }

    private func applyTheme(mode: ThemeMode) {
        configureTheme(mode.theme)
    }

    private func presentToast(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
