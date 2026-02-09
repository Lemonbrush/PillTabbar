//
//  BaseDemoViewController.swift
//  PillTabBarDemo
//
//  Created by Alexander Rubtsov on 09.02.2026.
//

import UIKit

class BaseDemoViewController: UIViewController {

    // MARK: - Properties
    
    weak var actions: DemoActions?

    // MARK: - Private properties
    
    private let content = UIStackView()
    private let gradientLayer = CAGradientLayer()
    private let gradient: (UIColor, UIColor)

    // MARK: - Construction
    
    init(title: String, actions: DemoActions, gradient: (UIColor, UIColor)) {
        self.actions = actions
        self.gradient = gradient
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        gradientLayer.colors = [gradient.0.cgColor, gradient.1.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        view.layer.insertSublayer(gradientLayer, at: 0)

        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 16
        containerView.layer.masksToBounds = true
        view.addSubview(containerView)

        content.axis = .vertical
        content.spacing = 8
        content.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(content)

        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            content.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            content.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            content.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
        ])
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // MARK: - Functions
    
    func addHeader(_ text: String) {
        let label = UILabel()
        label.text = text
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 24, weight: .bold)
        content.addArrangedSubview(label)
    }

    func addBody(_ text: String) {
        let label = UILabel()
        label.text = text
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .secondaryLabel
        content.addArrangedSubview(label)
    }

    func addButton(_ title: String, _ action: @escaping () -> Void) {
        let button = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = title
        config.cornerStyle = .large
        config.baseBackgroundColor = .lightGray.withAlphaComponent(0.2)
        config.baseForegroundColor = UIColor.label
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        button.configuration = config
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        content.addArrangedSubview(button)
    }
    
    func addSpacing(_ size: CGFloat) {
        let spaceView = UIView()
        spaceView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            spaceView.heightAnchor.constraint(equalToConstant: size)
        ])
        content.addArrangedSubview(spaceView)
    }
}

