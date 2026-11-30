//
//  WorldListLayout.swift
//  World
//

import SwiftUI

/// 세계 목록의 공통 여백. 시안: 카드 오른쪽에 색인(24)과 여백(8), 간격(4).
///
/// 앞 여백은 다른 탭(`appScreenPadding()`)과 같은 화면 여백(`WorldScreenMargin`)에서 잰다.
/// 뒤 여백은 색인 자리를 비워야 하므로 화면 여백과 상관없이 고정한다.
enum WorldListLayout {
    /// 카드 오른쪽 끝에서 화면 끝까지.
    static let cardTrailing: CGFloat = 36
    /// 색인의 화면 오른쪽 여백.
    static let indexTrailing: CGFloat = 8
    /// 색인 칸 하나의 높이와 칸 사이 간격. 들어갈 칸 수를 셀 때(`IndexBarOverlay.capacity`)도 쓴다.
    nonisolated static let indexKeyHeight: CGFloat = 22
    nonisolated static let indexSpacing: CGFloat = 2
    /// 카드 안 행 내용의 앞 여백(화면 여백에 더한다).
    static let rowInnerLeading: CGFloat = 16
    /// 카드 안 행 내용의 뒤 여백(카드 바깥 36 + 카드 안 4).
    static let rowTrailing: CGFloat = 40
    static let rowVertical: CGFloat = 0
    /// 머리 글자 앞 여백(화면 여백에 더한다).
    static let headerInnerLeading: CGFloat = 4

    /// 카드 행의 내용 여백.
    static func rowInsets(screen: CGFloat) -> EdgeInsets {
        EdgeInsets(top: rowVertical, leading: screen + rowInnerLeading, bottom: rowVertical, trailing: rowTrailing)
    }

    /// 카드 위 머리 글자 행의 여백.
    static func headerRowInsets(screen: CGFloat) -> EdgeInsets {
        EdgeInsets(top: 0, leading: screen + headerInnerLeading, bottom: 0, trailing: rowTrailing)
    }

    /// 머리 영역(세계 현황 등)의 여백. 화면 폭을 다 쓴다.
    static func screenInsets(screen: CGFloat) -> EdgeInsets {
        EdgeInsets(top: 0, leading: screen, bottom: 0, trailing: screen)
    }
}
