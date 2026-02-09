//
//  PillTabBarController+PillTabBarControllerProtocol.swift
//  PillTabBar
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

extension PillTabBarController: PillTabBarControllerProtocol {
    public func didTapTabBarButton(at index: Int) {
        guard index >= 0, index < hostedControllers.count else {
            return
        }

        if index == selectedIndex {
            pillTabBarViewDidReselectIndex(index)
            return
        }

        selectTab(tabs[index].id, requirePermission: true, animated: true)
    }

    private func pillTabBarViewDidReselectIndex(_ index: Int) {
        guard let nav = hostedControllers[index] as? UINavigationController else { return }
        if nav.viewControllers.count > 1 {
            nav.popToRootViewController(animated: true)
        }
    }
}
