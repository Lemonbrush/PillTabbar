//
//  TabBarView.swift
//  Drawer
//

import UIKit

@MainActor
public protocol PillTabBarControllerProtocol: AnyObject {
    func didTapTabBarButton(at index: Int)
}

@MainActor
final class PillTabBarView: UIView {

    struct Constants {
        static let tabBarHeight: CGFloat = 56
        static let cornerRadius = tabBarHeight / 2
        static let selectedPillVerticalInset: CGFloat = 6
        static let interItemSpacing: CGFloat = 8
        static let contentHorizontalPadding: CGFloat = 5
    }

    struct TabItem: Equatable {
        let id: String
        let title: String

        /// Image for unselected state
        let unselectedImage: UIImage?

        /// Image for selected state (fallbacks to `image` if nil)
        let selectedImage: UIImage?
    }

    weak var tabBarController: PillTabBarControllerProtocol?

    private var theme: PillTabBarTheme
    private var items: [TabItem]

    private var buttons: [UIButton] = []
    private let indicatorView = UIView()
    private let blurView: UIVisualEffectView

    private var badgeViews: [Int: PillTabBarBadgeView] = [:]

    private(set) var selectedIndex: Int = 0
    private var maxSelectedButtonWidth: CGFloat = 0
    private var titles: [Int: AttributedString] = [:]

    private var lastSize: CGSize = .zero

    init(theme: PillTabBarTheme, items: [TabItem]) {
        self.theme = theme
        self.items = items
        self.blurView = UIVisualEffectView(effect: UIBlurEffect(style: theme.metrics.blurStyle))
        super.init(frame: .zero)
        setup()
    }

    @available(*, unavailable)
    override init(frame: CGRect) {
        fatalError("Use init(theme:items:)")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        layer.cornerRadius = Constants.cornerRadius
        layer.masksToBounds = false
        blurView.frame = bounds

        layer.shadowColor = theme.colors.shadow.cgColor
        layer.shadowOpacity = 1
        layer.shadowRadius = 18
        layer.shadowOffset = CGSize(width: 0, height: 10)
        layer.shadowPath = UIBezierPath(
            roundedRect: bounds,
            cornerRadius: Constants.cornerRadius
        ).cgPath

        if bounds.size != lastSize {
            lastSize = bounds.size
            layoutButtons(animated: false)
        }
    }
}

// MARK: - Public

extension PillTabBarView {

    func setTheme(_ theme: PillTabBarTheme, animated: Bool = true) {
        self.theme = theme

        let applyTheme = { [weak self] in
            guard let self else { return }

            self.blurView.effect = UIBlurEffect(style: theme.metrics.blurStyle)
            self.blurView.layer.cornerRadius = Constants.cornerRadius

            self.indicatorView.backgroundColor = theme.colors.pill

            self.layer.shadowColor = theme.colors.shadow.cgColor
            self.layer.shadowOpacity = 1
            self.layer.shadowRadius = 18
            self.layer.shadowOffset = CGSize(width: 0, height: 10)
            self.layer.shadowPath = UIBezierPath(
                roundedRect: self.bounds,
                cornerRadius: Constants.cornerRadius
            ).cgPath

            for (_, badge) in self.badgeViews {
                badge.backgroundColor = theme.colors.badgeBackground
                badge.label.textColor = theme.colors.badgeForeground
            }

            self.titles.removeAll()
            self.maxSelectedButtonWidth = 0

            for (idx, button) in self.buttons.enumerated() {
                var attrs = AttributeContainer()
                attrs.font = theme.metrics.titleFont
                let attributedTitle = AttributedString(self.items[idx].title, attributes: attrs)
                self.titles[idx] = attributedTitle

                // Measure max selected width
                button.configuration?.attributedTitle = attributedTitle
                self.maxSelectedButtonWidth = max(self.maxSelectedButtonWidth, button.intrinsicContentSize.width)

                // Apply title only for selected
                button.configuration?.attributedTitle = (idx == self.selectedIndex) ? attributedTitle : nil
                button.setNeedsUpdateConfiguration()
            }

            self.lastSize = .zero
            self.layoutButtons(animated: false)
        }

        if animated {
            UIView.transition(
                with: self,
                duration: 0.25,
                options: [.transitionCrossDissolve, .allowUserInteraction, .beginFromCurrentState],
                animations: applyTheme
            )
        } else {
            applyTheme()
        }
    }

    func setSelectedIndex(_ index: Int, animated: Bool = true) {
        guard buttons.indices.contains(index), index != selectedIndex else {
            return
        }

        let old = selectedIndex
        selectedIndex = index

        let oldButton = buttons[old]
        let newButton = buttons[index]

        let oldTitle = titles[oldButton.tag]
        let newTitle = titles[newButton.tag]

        if animated {
            // Make sure titles exist for transitions
            oldButton.configuration?.attributedTitle = oldTitle
            newButton.configuration?.attributedTitle = newTitle

            oldButton.isSelected = false
            newButton.isSelected = true

            // Force icon + colors refresh (selectedImage logic is in configurationUpdateHandler)
            oldButton.setNeedsUpdateConfiguration()
            newButton.setNeedsUpdateConfiguration()

            layoutButtons(animated: true)

            UIView.transition(
                with: oldButton,
                duration: 0.22,
                options: [.transitionCrossDissolve, .allowUserInteraction, .beginFromCurrentState]
            ) {
                oldButton.configuration?.attributedTitle = nil
            }

            UIView.transition(
                with: newButton,
                duration: 0.22,
                options: [.transitionCrossDissolve, .allowUserInteraction, .beginFromCurrentState]
            ) {
                newButton.configuration?.attributedTitle = newTitle
            }
        } else {
            oldButton.isSelected = false
            newButton.isSelected = true

            oldButton.configuration?.attributedTitle = nil
            newButton.configuration?.attributedTitle = newTitle

            oldButton.setNeedsUpdateConfiguration()
            newButton.setNeedsUpdateConfiguration()

            layoutButtons(animated: false)
        }
    }

    func setBadge(_ value: String?, at index: Int, animated: Bool = true) {
        badgeViews[index]?.set(value: value, animated: animated)
        layoutButtons(animated: false)
    }

    func updateTabs(
        _ newItems: [TabItem],
        selectedIndex: Int? = nil,
        animated: Bool = true
    ) {
        items = newItems

        let target: Int
        if let selectedIndex {
            target = max(0, min(selectedIndex, max(newItems.count - 1, 0)))
        } else {
            target = max(0, min(self.selectedIndex, max(newItems.count - 1, 0)))
        }

        for b in buttons { b.removeFromSuperview() }
        for (_, badge) in badgeViews { badge.removeFromSuperview() }
        buttons.removeAll()
        badgeViews.removeAll()
        titles.removeAll()
        maxSelectedButtonWidth = 0
        indicatorView.frame = .zero

        setButtons()

        self.selectedIndex = target
        for (idx, button) in buttons.enumerated() {
            button.isSelected = (idx == target)
            button.configuration?.attributedTitle = (idx == target) ? titles[button.tag] : nil
            button.setNeedsUpdateConfiguration()
        }

        lastSize = .zero
        
        layoutButtons(animated: animated)
    }
}

// MARK: - Private

private extension PillTabBarView {

    func setup() {
        backgroundColor = .clear

        addSubview(blurView)
        blurView.clipsToBounds = true
        blurView.layer.cornerRadius = Constants.cornerRadius

        let tintView = UIView(frame: .zero)
        tintView.translatesAutoresizingMaskIntoConstraints = false
        tintView.backgroundColor = theme.colors.backgroundTint
        tintView.tag = 9991
        blurView.contentView.addSubview(tintView)
        NSLayoutConstraint.activate([
            tintView.leadingAnchor.constraint(equalTo: blurView.contentView.leadingAnchor),
            tintView.trailingAnchor.constraint(equalTo: blurView.contentView.trailingAnchor),
            tintView.topAnchor.constraint(equalTo: blurView.contentView.topAnchor),
            tintView.bottomAnchor.constraint(equalTo: blurView.contentView.bottomAnchor)
        ])

        indicatorView.backgroundColor = theme.colors.pill
        indicatorView.isUserInteractionEnabled = false
        blurView.contentView.addSubview(indicatorView)

        setButtons()
    }

    func setButtons() {
        buttons = items.enumerated().map { idx, item in
            let button = makeButton(item: item, index: idx)
            button.tag = idx
            button.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
            blurView.contentView.addSubview(button)

            let badge = PillTabBarBadgeView()
            badge.backgroundColor = theme.colors.badgeBackground
            badge.label.textColor = theme.colors.badgeForeground
            blurView.contentView.addSubview(badge)
            badgeViews[idx] = badge

            return button
        }

        selectedIndex = 0
        if let first = buttons.first {
            first.isSelected = true
            first.configuration?.attributedTitle = titles[first.tag]
            first.setNeedsUpdateConfiguration()
        }
    }

    @objc func buttonTapped(_ sender: UIButton) {
        tabBarController?.didTapTabBarButton(at: sender.tag)
    }

    func makeButton(item: TabItem, index: Int) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.background.backgroundColor = .clear

        // initial image (unselected by default; selection is handled in update handler)
        config.image = item.unselectedImage?.withRenderingMode(.alwaysTemplate)
        config.imagePlacement = .leading
        config.imagePadding = 8
        config.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
        config.titleLineBreakMode = .byTruncatingTail

        var attributes = AttributeContainer()
        attributes.font = theme.metrics.titleFont
        let attributedTitle = AttributedString(item.title, attributes: attributes)
        titles[index] = attributedTitle

        config.attributedTitle = nil

        let button = UIButton(configuration: config)
        button.clipsToBounds = true

        // Measure maxSelectedButtonWidth using the title present
        button.configuration?.attributedTitle = attributedTitle
        maxSelectedButtonWidth = max(maxSelectedButtonWidth, button.intrinsicContentSize.width)
        button.configuration?.attributedTitle = nil

        button.configurationUpdateHandler = { [weak self] btn in
            guard let self else { return }

            btn.configuration?.baseForegroundColor = btn.isSelected
                ? self.theme.colors.selectedForeground
                : self.theme.colors.unselectedForeground

            let icon = (btn.isSelected ? (item.selectedImage ?? item.unselectedImage) : item.unselectedImage)
            btn.configuration?.image = icon?.withRenderingMode(.alwaysTemplate)
        }

        return button
    }

    func layoutButtons(animated: Bool) {
        guard !buttons.isEmpty else { return }

        let width = bounds.width
        let height = bounds.height

        let horizontalPadding = Constants.contentHorizontalPadding
        let interItem = Constants.interItemSpacing

        let count = buttons.count
        let spacing = interItem * CGFloat(max(count - 1, 0))

        let maxPossibleSelected = width - (horizontalPadding * 2) - spacing
        let selectedWidth = max(0, min(maxSelectedButtonWidth, maxPossibleSelected))

        let availableForOthers = width - (horizontalPadding * 2) - spacing - selectedWidth
        let rawOther = availableForOthers / CGFloat(max(count - 1, 1))

        var nextX = horizontalPadding

        let applyFrames = {
            for idx in self.buttons.indices {
                let button = self.buttons[idx]
                let w = (idx == self.selectedIndex) ? selectedWidth : rawOther
                let frame = CGRect(x: nextX, y: 0, width: w, height: height)
                button.frame = frame
                nextX = frame.maxX + interItem
            }

            let targetFrame = self.buttons[self.selectedIndex].frame.insetBy(dx: 0, dy: Constants.selectedPillVerticalInset)
            self.indicatorView.frame = targetFrame
            self.indicatorView.layer.cornerRadius = targetFrame.height / 2

            if let tintView = self.blurView.contentView.viewWithTag(9991) {
                tintView.backgroundColor = self.theme.colors.backgroundTint
            }
        }

        if animated {
            UIView.animate(
                withDuration: self.theme.metrics.animationDuration,
                delay: 0,
                usingSpringWithDamping: self.theme.metrics.animationDamping,
                initialSpringVelocity: self.theme.metrics.animationVelocity,
                options: [.allowUserInteraction, .beginFromCurrentState],
                animations: applyFrames
            )
        } else {
            applyFrames()
        }

        for button in buttons {
            guard let badge = badgeViews[button.tag] else { continue }

            let fitting = badge.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
            let w = max(18, fitting.width)
            let h = max(18, fitting.height)

            let x = min(button.frame.maxX - w * 0.65, bounds.maxX - w - 6)
            let y: CGFloat = 6

            let frame = CGRect(x: x, y: y, width: w, height: h)

            let apply = {
                badge.frame = frame
                badge.layer.cornerRadius = h / 2
            }

            if animated {
                UIView.animate(
                    withDuration: 0.18,
                    delay: 0,
                    options: [.beginFromCurrentState, .allowUserInteraction],
                    animations: apply
                )
            } else {
                apply()
            }
        }
    }
}
