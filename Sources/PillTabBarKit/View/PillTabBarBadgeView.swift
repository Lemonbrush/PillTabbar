import UIKit

@MainActor
final class PillTabBarBadgeView: UIView {

    // MARK: - UI

    let label = UILabel()

    // MARK: - Lifecycle

    override init(frame: CGRect) {
        super.init(frame: frame)

        isUserInteractionEnabled = false

        label.font = .systemFont(ofSize: 12, weight: .bold)
        label.textAlignment = .center

        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            label.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2)
        ])

        isHidden = true
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - API

    func set(value: String?, animated: Bool) {
        if value?.isEmpty != false {
            hide(animated: animated)
            return
        }

        label.text = value
        show(animated: animated)
    }

    private func hide(animated: Bool) {
        guard !isHidden else { return }

        let changes = {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }

        let completion: (Bool) -> Void = { _ in
            self.isHidden = true
        }

        if animated {
            UIView.animate(
                withDuration: 0.18,
                delay: 0,
                options: [.beginFromCurrentState, .allowUserInteraction],
                animations: changes,
                completion: completion
            )
        } else {
            changes()
            completion(true)
        }
    }

    private func show(animated: Bool) {
        isHidden = false

        let changes = {
            self.alpha = 1
            self.transform = .identity
        }

        if animated {
            UIView.animate(
                withDuration: 0.22,
                delay: 0,
                usingSpringWithDamping: 0.75,
                initialSpringVelocity: 0.6,
                options: [.beginFromCurrentState, .allowUserInteraction],
                animations: changes
            )
        } else {
            changes()
        }
    }
}
