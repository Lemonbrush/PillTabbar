import UIKit

@MainActor
public protocol PillTabBarControllerDelegate: AnyObject {
    /// Return `false` to prevent switching to the requested tab.
    func onTryTabChange(tab: any PillTab, viewController: UIViewController) -> Bool
}

/// A container controller that hosts one navigation controller per tab and renders a custom "pill" tab bar.
@MainActor
open class PillTabBarController<Tab: PillTab>: UIViewController {

    // MARK: - Public

    public weak var delegate: PillTabBarControllerDelegate?

    public private(set) var selectedTab: Tab?
    public private(set) var isCustomTabBarHidden = false

    public private(set) var tabs: [PillTabBarItem<Tab>] = []

    public private(set) var theme: PillTabBarTheme = .default
    
    var hostedControllers: [UIViewController] = []
    var selectedIndex: Int {
        guard let selectedTab else {
            return 0
        }
        return tabs.firstIndex(where: { $0.id == selectedTab }) ?? 0
    }

    // MARK: - Private

    private let containerView = UIView()
    private lazy var tabBarView = PillTabBarView(theme: theme, items: [])

    private var tabBarBottomConstraint: NSLayoutConstraint?
    private var tabBarLeadingConstraint: NSLayoutConstraint?
    private var tabBarTrailingConstraint: NSLayoutConstraint?

    // MARK: - Init

    public init() {
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    open override func viewDidLoad() {
        super.viewDidLoad()
        setupLayout()
        tabBarView.tabBarController = self

        if !tabs.isEmpty {
            applyTabsChange(initialSelection: selectedTab, animated: false)
        }
    }

    // MARK: - Public API

    public func configureTheme(_ theme: PillTabBarTheme, animated: Bool = true) {
        self.theme = theme
        
        tabBarView.setTheme(theme, animated: animated)

        tabBarBottomConstraint?.constant = -theme.metrics.bottomInset
        tabBarLeadingConstraint?.constant = theme.metrics.horizontalInset
        tabBarTrailingConstraint?.constant = -theme.metrics.horizontalInset

        view.layoutIfNeeded()
    }

    public func setTabs(
        _ tabs: [PillTabBarItem<Tab>],
        initialSelection: Tab? = nil
    ) {
        self.tabs = tabs
        applyTabsChange(initialSelection: initialSelection, animated: false)
    }

    /// Select a tab by identifier.
    /// - Parameters:
    ///   - requirePermission: If true, `delegate` is asked whether selection is allowed.
    public func selectTab(_ tab: Tab, requirePermission: Bool = false, animated: Bool = true) {
        guard let index = tabs.firstIndex(where: { $0.id == tab }), hostedControllers.indices.contains(index) else {
            return
        }

        // Already selected
        if selectedTab == tab, children.first === hostedControllers[index] {
            return
        }

        if requirePermission,
           let delegate,
           let targetVC = tabs.first(where: { $0.id == tab })?.navigationController,
           delegate.onTryTabChange(tab: tab, viewController: targetVC) == false {
            return
        }

        selectedTab = tab
        tabBarView.setSelectedIndex(index, animated: animated)

        let newController = hostedControllers[index]
        if children.first === newController {
            return
        }

        // Swap child without inheriting tabbar's spring animation.
        UIView.performWithoutAnimation { [weak self] in
            guard let self else { return }
            if let old = children.first { remove(child: old) }
            add(child: newController, into: containerView)
            view.layoutIfNeeded()
        }
    }

    public func setCustomTabBarHidden(_ hidden: Bool, animated: Bool = true) {
        guard hidden != isCustomTabBarHidden else { return }
        isCustomTabBarHidden = hidden

        let animations = { [weak self] in
            guard let self else { return }
            // Move below the screen edge.
            let offscreen = theme.metrics.bottomInset + theme.metrics.height + 30
            tabBarBottomConstraint?.constant = hidden ? offscreen : -theme.metrics.bottomInset
            tabBarView.alpha = hidden ? 0 : 1
            view.layoutIfNeeded()
        }

        if animated {
            UIView.animate(
                withDuration: 0.35,
                delay: 0,
                usingSpringWithDamping: 0.86,
                initialSpringVelocity: 0.8,
                options: [.allowUserInteraction, .beginFromCurrentState],
                animations: animations
            )
        } else {
            animations()
        }
    }

    public func setBadge(_ value: String?, for tab: Tab, animated: Bool = true) {
        guard let index = tabs.firstIndex(where: { $0.id == tab }) else { return }
        tabBarView.setBadge(value, at: index, animated: animated)
    }
}

// MARK: - Layout

private extension PillTabBarController {

    func setupLayout() {
        view.backgroundColor = .systemBackground

        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.topAnchor.constraint(equalTo: view.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        tabBarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tabBarView)

        let guide = view.safeAreaLayoutGuide

        tabBarBottomConstraint = tabBarView.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -theme.metrics.bottomInset)
        tabBarLeadingConstraint = tabBarView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: theme.metrics.horizontalInset)
        tabBarTrailingConstraint = tabBarView.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -theme.metrics.horizontalInset)

        tabBarBottomConstraint?.isActive = true
        tabBarLeadingConstraint?.isActive = true
        tabBarTrailingConstraint?.isActive = true

        tabBarView.heightAnchor.constraint(equalToConstant: theme.metrics.height).isActive = true
    }

    func applyTabsChange(initialSelection: Tab? = nil, animated: Bool) {
        guard !tabs.isEmpty else {
            if let old = children.first { remove(child: old) }
            hostedControllers = []
            selectedTab = nil
            tabBarView.updateTabs([], selectedIndex: 0, animated: animated)
            return
        }

        hostedControllers = tabs.map { $0.navigationController }

        let preferred = initialSelection ?? selectedTab
        let nextSelected: Tab = {
            if let preferred, tabs.contains(where: { $0.id == preferred }) {
                return preferred
            }
            return tabs[0].id
        }()

        selectedTab = nextSelected

        let idx = tabs.firstIndex(where: { $0.id == nextSelected }) ?? 0

        let items: [PillTabBarView.TabItem] = tabs.map {
            .init(
                id: $0.id.stableId,
                title: $0.title,
                unselectedImage: $0.unselectedImage,
                selectedImage: $0.selectedImage
            )
        }

        tabBarView.updateTabs(items, selectedIndex: idx, animated: animated)

        let newController = hostedControllers[idx]
        if let current = children.first, current === newController {
            return
        }

        if let old = children.first {
            remove(child: old)
        }
        add(child: newController, into: containerView)
    }

    func add(child: UIViewController, into container: UIView) {
        addChild(child)
        child.view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(child.view)

        NSLayoutConstraint.activate([
            child.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            child.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            child.view.topAnchor.constraint(equalTo: container.topAnchor),
            child.view.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        child.didMove(toParent: self)
    }

    func remove(child: UIViewController) {
        child.willMove(toParent: nil)
        child.view.removeFromSuperview()
        child.removeFromParent()
    }
}
