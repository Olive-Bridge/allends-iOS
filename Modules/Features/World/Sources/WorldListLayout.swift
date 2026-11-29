//
//  WorldListLayout.swift
//  World
//

import SwiftUI

/// 세계 목록의 공통 여백. 시안: 카드 오른쪽에 색인(24)과 여백(8), 간격(4).
enum WorldListLayout {
    /// 카드 오른쪽 끝에서 화면 끝까지.
    static let cardTrailing: CGFloat = 36
    /// 색인의 화면 오른쪽 여백.
    static let indexTrailing: CGFloat = 8
    /// 색인 칸 하나의 높이와 칸 사이 간격. 들어갈 칸 수를 셀 때(`IndexBarOverlay.capacity`)도 쓴다.
    nonisolated static let indexKeyHeight: CGFloat = 22
    nonisolated static let indexSpacing: CGFloat = 2
    /// 카드 안 행 내용의 앞 여백(화면 여백 20 + 카드 안 16).
    static let rowLeading: CGFloat = 36
    /// 카드 안 행 내용의 뒤 여백(카드 바깥 36 + 카드 안 4).
    static let rowTrailing: CGFloat = 40
    static let rowVertical: CGFloat = 0
    /// 머리 글자 앞 여백(화면 여백 20 + 4).
    static let headerLeading: CGFloat = 24
    /// 머리 영역(세계 현황 등)의 좌우 여백.
    static let screenHorizontal: CGFloat = 20

    /// 카드 행의 내용 여백.
    static var rowInsets: EdgeInsets {
        EdgeInsets(top: rowVertical, leading: rowLeading, bottom: rowVertical, trailing: rowTrailing)
    }
}
