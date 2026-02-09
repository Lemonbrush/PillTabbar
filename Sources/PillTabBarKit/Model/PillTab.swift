import UIKit

/// A tab identifier for `PillTabBarController`.
///
/// Recommended: use `String` raw values to guarantee stable identifiers across app launches.
public protocol PillTab: CaseIterable, Hashable {
    /// A stable identifier for diffing / persistence.
    var stableId: String { get }
}

public extension PillTab {
    var stableId: String { String(describing: self) }
}

public extension PillTab where Self: RawRepresentable, Self.RawValue == String {
    var stableId: String { rawValue }
}

/// A single tab configuration for `PillTabBarController`.
public struct PillTabBarItem<Tab: PillTab>: Equatable {
    public let id: Tab
    public let title: String

    public let selectedImage: UIImage
    public let unselectedImage: UIImage

    /// Each tab is hosted in its own navigation controller (created internally).
    public let navigationController: UINavigationController

    @MainActor
    public init(
        id: Tab,
        title: String,
        selectedImage: UIImage,
        unselectedImage: UIImage? = nil,
        rootViewController: UIViewController,
        navigationControllerFactory: @MainActor (UIViewController) -> UINavigationController = { UINavigationController(rootViewController: $0) }
    ) {
        self.id = id
        self.title = title
        self.selectedImage = selectedImage
        self.unselectedImage = unselectedImage ?? selectedImage
        self.navigationController = navigationControllerFactory(rootViewController)
    }

    /// Advanced initializer when you already own the navigation controller.
    public init(
        id: Tab,
        title: String,
        selectedImage: UIImage,
        unselectedImage: UIImage? = nil,
        navigationController: UINavigationController
    ) {
        self.id = id
        self.title = title
        self.selectedImage = selectedImage
        self.unselectedImage = unselectedImage ?? selectedImage
        self.navigationController = navigationController
    }
}
