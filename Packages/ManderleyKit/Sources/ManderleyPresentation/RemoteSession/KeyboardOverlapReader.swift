import SwiftUI
import UIKit

/// Reports how much of its own bottom edge the key bar and the keyboard below it
/// cover.
///
/// It measures the bar itself. UIKit's `keyboardLayoutGuide` and the frames in
/// the keyboard notifications can both stay wrong after the bar was shown
/// without the keyboard, such as when an alert takes the focus.
struct KeyboardOverlapReader: UIViewRepresentable {
    let keyBar: UIView
    @Binding var overlap: CGFloat

    func makeUIView(context: Context) -> KeyboardOverlapView {
        KeyboardOverlapView(keyBar: keyBar)
    }

    func updateUIView(_ view: KeyboardOverlapView, context: Context) {
        view.onChange = { overlap = $0 }
    }
}

final class KeyboardOverlapView: UIView {
    var onChange: (CGFloat) -> Void = { _ in }

    private let keyBar: UIView
    private var reported: CGFloat = 0

    init(keyBar: UIView) {
        self.keyBar = keyBar
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        for name in [
            UIResponder.keyboardWillChangeFrameNotification,
            UIResponder.keyboardDidChangeFrameNotification,
            UIResponder.keyboardDidHideNotification,
        ] {
            NotificationCenter.default.addObserver(
                self, selector: #selector(report), name: name, object: nil)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func layoutSubviews() {
        super.layoutSubviews()
        report()
    }

    @objc private func report() {
        // UIKit moves the bar right after it posts the notification, and SwiftUI
        // state must not change during a layout pass.
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let overlap = self.overlap
            guard overlap != reported else { return }
            reported = overlap
            onChange(overlap)
        }
    }

    private var overlap: CGFloat {
        guard let window, let barWindow = keyBar.window else { return 0 }
        // The keyboard has a window of its own.
        let screen = window.screen.coordinateSpace
        let barTop = keyBar.convert(keyBar.bounds, to: barWindow.screen.coordinateSpace).minY
        let bottom = convert(bounds, to: screen).maxY
        return min(max(0, bottom - barTop), bounds.height)
    }
}
