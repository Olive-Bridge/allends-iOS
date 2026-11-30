//
//  KeyboardDismissOnTap.swift
//  DesignSystem
//

import SwiftUI
import UIKit

/// 이 뷰가 놓인 창에 `KeyboardDismissTapRecognizer` 를 단다. 시트도 같은 창에 뜨므로 앱 루트에 한 번만 붙인다.
private struct KeyboardDismissOnTap: UIViewRepresentable {
    func makeUIView(context _: Context) -> InstallerView {
        InstallerView()
    }

    func updateUIView(_: InstallerView, context _: Context) {}

    final class InstallerView: UIView {
        private let recognizer = KeyboardDismissTapRecognizer()

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder _: NSCoder) {
            preconditionFailure("코드로만 만든다.")
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            recognizer.view?.removeGestureRecognizer(recognizer)
            window?.addGestureRecognizer(recognizer)
        }
    }
}

public extension View {
    /// 입력 칸 밖을 누르면 키보드를 내린다. 앱 루트에 한 번 붙인다.
    func appDismissesKeyboardOnTap() -> some View {
        background(KeyboardDismissOnTap().allowsHitTesting(false))
    }
}
