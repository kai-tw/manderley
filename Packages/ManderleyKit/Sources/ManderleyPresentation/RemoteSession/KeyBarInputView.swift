import SwiftUI
import UIKit

/// Lets UIKit show the key bar as part of the keyboard.
final class KeyBarInputView: UIInputView {
    init(viewModel: KeyBarViewModel) {
        super.init(
            frame: CGRect(x: 0, y: 0, width: 0, height: KeyBarView.height),
            inputViewStyle: .keyboard)
        // The keyboard style alone lets the remote picture show through the keys.
        backgroundColor = .secondarySystemBackground
        allowsSelfSizing = true
        autoresizingMask = [.flexibleWidth, .flexibleHeight]

        let content = UIHostingConfiguration { KeyBarView(viewModel: viewModel) }
            .margins(.all, 0)
            .makeContentView()
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)
        // With an external keyboard the bar sits at the screen's bottom edge,
        // where the safe area keeps it above the home indicator.
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: topAnchor),
            content.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
            content.heightAnchor.constraint(equalToConstant: KeyBarView.height),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: UIView.noIntrinsicMetric)
    }
}
