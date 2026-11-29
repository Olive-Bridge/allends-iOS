//
//  PinStyle.swift
//  World
//

import DesignSystem

/// 고정 동작의 아이콘과 문구. 핀 버튼, 밀기, 길게 누르기 메뉴, 국가 상세 툴바가 함께 쓴다.
enum PinStyle {
    static func icon(isPinned: Bool) -> AppIcon {
        isPinned ? .pinFilled : .pin
    }

    /// 지금 상태에서 할 수 있는 동작의 이름.
    static func actionTitle(isPinned: Bool) -> String {
        isPinned ? String(localized: "고정 해제", bundle: .localizedModule) : String(localized: "고정", bundle: .localizedModule)
    }
}
