//
//  PinnedOrder.swift
//  World
//

import SwiftUI

/// 고정한 나라의 순서 계산.
enum PinnedOrder {
    /// 보이는 고정 목록 안에서 옮긴 결과를 전체 고정 목록에 반영한다.
    ///
    /// 검색이나 대륙 탭 때문에 보이지 않는 고정 나라는 순서를 유지한 채 뒤로 보낸다.
    static func reorder(pinned: [String], visible: [String], from source: IndexSet, to destination: Int) -> [String] {
        var moved = visible
        moved.move(fromOffsets: source, toOffset: destination)
        let visibleSet = Set(visible)
        return moved + pinned.filter { !visibleSet.contains($0) }
    }
}
