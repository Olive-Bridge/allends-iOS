//
//  ListTopPreferenceKey.swift
//  World
//

import SwiftUI

/// 목록 제목 행("전체 197개국")의 아래 끝 y. 색인이 그 아래에서 시작하도록 쓴다.
///
/// 행이 화면 밖으로 나가 사라지면 기본값 0 으로 돌아가 색인이 위에 붙는다.
struct ListTopPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
