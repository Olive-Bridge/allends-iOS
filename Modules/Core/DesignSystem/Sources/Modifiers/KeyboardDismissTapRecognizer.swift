//
//  KeyboardDismissTapRecognizer.swift
//  DesignSystem
//

import UIKit

/// 입력 칸 밖을 누르면 편집을 끝내 키보드를 내리는 창 단위 탭 인식기.
///
/// 누른 동작을 가로채지 않는다(`cancelsTouchesInView = false`, 다른 인식기와 함께 인식). 목록 줄이나 버튼을 누르면
/// 그 동작도 그대로 일어난다. 편집 중인 입력 칸과 같은 줄을 누르면(검색 칸의 지우기 버튼 등) 키보드를 둔다.
///
/// 키보드가 떠 있을 때만 입력 칸을 찾는다. 찾기는 화면의 뷰를 모두 훑으므로, 키보드가 없을 때(대부분의 터치)는 하지 않는다.
final class KeyboardDismissTapRecognizer: UITapGestureRecognizer, UIGestureRecognizerDelegate {
    private var isKeyboardVisible = false

    init() {
        super.init(target: nil, action: nil)
        addTarget(self, action: #selector(endEditing))
        cancelsTouchesInView = false
        delegate = self
        let center = NotificationCenter.default
        center.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillShow() {
        isKeyboardVisible = true
    }

    @objc private func keyboardWillHide() {
        isKeyboardVisible = false
    }

    @objc private func endEditing() {
        view?.endEditing(true)
    }

    func gestureRecognizer(
        _: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith _: UIGestureRecognizer
    ) -> Bool {
        true
    }

    func gestureRecognizer(_: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard isKeyboardVisible, let window = view as? UIWindow, let editing = Self.editingInput(in: window) else {
            return false
        }
        // 편집 중인 칸의 위아래 범위를 창 너비로 넓힌 줄. 칸 옆 버튼이 이 줄 안에 있다.
        let field = editing.convert(editing.bounds, to: window)
        let row = CGRect(x: window.bounds.minX, y: field.minY, width: window.bounds.width, height: field.height)
        return !row.contains(touch.location(in: window))
    }

    /// 지금 편집 중인 입력 칸. 키보드가 없으면 `nil` 이라 탭을 받지 않는다.
    private static func editingInput(in root: UIView) -> UIView? {
        if root.isFirstResponder, root is UITextInput {
            return root
        }
        for subview in root.subviews {
            if let found = editingInput(in: subview) {
                return found
            }
        }
        return nil
    }
}
