import BlurTransition
import SwiftUI
import UIKit

/// The UIKit side: push and pop with `useBlurTransition()`, a modal with `presentWithBlur`.
struct UIKitDemo: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        let navigation = UINavigationController(rootViewController: CityViewController(city: .sanFrancisco))
        navigation.navigationBar.prefersLargeTitles = false
        navigation.useBlurTransition()
        return navigation
    }

    func updateUIViewController(_ navigation: UINavigationController, context: Context) {}
}

final class CityViewController: UIViewController {
    enum City { case sanFrancisco, siliconValley }

    let city: City

    init(city: City) {
        self.city = city
        super.init(nibName: nil, bundle: nil)
        title = city == .sanFrancisco ? "UIKit" : "Pushed"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        let poster = UIHostingController(rootView: city == .sanFrancisco ? Poster.sanFrancisco : Poster.siliconValley)
        addChild(poster)
        poster.view.frame = view.bounds
        poster.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(poster.view)
        poster.didMove(toParent: self)

        var buttons: [UIButton] = []
        if city == .sanFrancisco {
            buttons.append(button("Push", identifier: "push") { [weak self] in
                self?.navigationController?.pushViewController(CityViewController(city: .siliconValley), animated: true)
            })
        } else {
            let hint = UILabel()
            hint.text = "Swipe from the left edge to go back"
            hint.textColor = .white
            hint.font = .preferredFont(forTextStyle: .footnote)
            hint.adjustsFontForContentSizeCategory = true
            view.addSubview(hint)
            hint.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                hint.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                hint.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            ])
        }
        buttons.append(button("Present", identifier: "present") { [weak self] in
            self?.presentWithBlur(CardViewController(), configuration: .dark)
        })

        let stack = UIStackView(arrangedSubviews: buttons)
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -56),
            stack.widthAnchor.constraint(equalToConstant: 220),
        ])
    }

    private func button(_ title: String, identifier: String, action: @escaping () -> Void) -> UIButton {
        var configuration = UIButton.Configuration.demo()
        configuration.title = title
        configuration.buttonSize = .large
        let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in action() })
        button.accessibilityIdentifier = identifier
        return button
    }
}

/// A modal with a clear background: the blurred screen underneath shows through.
final class CardViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let title = UILabel()
        title.text = "Blurred modal"
        title.font = .preferredFont(forTextStyle: .largeTitle).bold
        title.adjustsFontForContentSizeCategory = true
        title.textColor = .white

        let text = UILabel()
        text.text = "The screen underneath stays visible and blurred.\nThe blur clears when you close this."
        text.numberOfLines = 0
        text.textAlignment = .center
        text.font = .preferredFont(forTextStyle: .body)
        text.adjustsFontForContentSizeCategory = true
        text.textColor = .white.withAlphaComponent(0.85)

        var configuration = UIButton.Configuration.demo()
        configuration.title = "Close"
        configuration.buttonSize = .large
        let close = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.dismiss(animated: true)
        })
        close.accessibilityIdentifier = "close"

        let stack = UIStackView(arrangedSubviews: [title, text, close])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: view.layoutMarginsGuide.leadingAnchor),
        ])
    }
}

private extension UIButton.Configuration {
    static func demo() -> UIButton.Configuration {
        if #available(iOS 26, *) { .glass() } else { .gray() }
    }
}

private extension UIFont {
    var bold: UIFont {
        fontDescriptor.withSymbolicTraits(.traitBold).map { UIFont(descriptor: $0, size: 0) } ?? self
    }
}
