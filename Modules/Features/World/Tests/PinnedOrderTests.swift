//
//  PinnedOrderTests.swift
//  WorldTests
//

import Foundation
import Testing
@testable import World

@Suite("PinnedOrder")
struct PinnedOrderTests {
    @Test("보이는 것만 옮기고 숨은 고정 나라는 순서를 지킨 채 뒤로 간다")
    func reorder_일부만보임_숨은나라뒤로() {
        let result = PinnedOrder.reorder(
            pinned: ["A", "B", "C", "D"],
            visible: ["A", "C"],
            from: IndexSet(integer: 1),
            to: 0
        )

        #expect(result == ["C", "A", "B", "D"])
    }

    @Test("모두 보이면 그대로 옮긴다")
    func reorder_모두보임_그대로이동() {
        let result = PinnedOrder.reorder(
            pinned: ["A", "B", "C"],
            visible: ["A", "B", "C"],
            from: IndexSet(integer: 0),
            to: 3
        )

        #expect(result == ["B", "C", "A"])
    }
}
