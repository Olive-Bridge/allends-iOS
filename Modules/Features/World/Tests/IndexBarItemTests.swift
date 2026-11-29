//
//  IndexBarItemTests.swift
//  WorldTests
//

import Testing
@testable import World

@Suite("IndexBarItem")
struct IndexBarItemTests {
    private static let all = Set(IndexKey.latinKeys)

    @Test("칸이 충분하면 섹션이 없는 키도 그대로 둔다")
    func items_칸충분_그대로() {
        let items = IndexBarItem.items(keys: IndexKey.koreanKeys, available: ["ㄱ"], capacity: 14)

        #expect(items == IndexKey.koreanKeys.map(IndexBarItem.key))
    }

    @Test("칸이 모자라면 섹션이 없는 키부터 뺀다")
    func items_칸모자람_없는키제외() {
        let items = IndexBarItem.items(keys: IndexKey.latinKeys, available: ["B", "M", "Z"], capacity: 11)

        #expect(items == [.key("B"), .key("M"), .key("Z")])
    }

    @Test("그래도 넘치면 처음과 마지막을 남기고 키와 점을 번갈아 칸 안에 넣는다", arguments: [11, 12, 25])
    func items_계속넘침_번갈아접음(capacity: Int) {
        let items = IndexBarItem.items(keys: IndexKey.latinKeys, available: Self.all, capacity: capacity)

        #expect(items.count <= capacity)
        #expect(items.first == .key("A"))
        #expect(items.last == .key("Z"))
        #expect(items.enumerated().allSatisfy { index, item in
            if case .fold = item {
                !index.isMultiple(of: 2)
            } else {
                index.isMultiple(of: 2)
            }
        })
    }

    @Test("접을 때 남는 키와 점은 모두 섹션이 있는 키다")
    func items_접기_모두갈수있는키() {
        // 병음은 I·U·V 로 시작하지 않는다.
        let available = Self.all.subtracting(["I", "U", "V"])

        let targets = IndexBarItem.items(keys: IndexKey.latinKeys, available: available, capacity: 7).map { item in
            switch item {
            case let .key(key), let .fold(key): key
            }
        }

        #expect(targets.allSatisfy(available.contains))
    }

    @Test("점은 사이에 접힌 키의 가운데로 간다")
    func items_점_접힌키가운데() {
        let items = IndexBarItem.items(keys: IndexKey.latinKeys, available: Self.all, capacity: 3)

        #expect(items == [.key("A"), .fold("M"), .key("Z")])
    }

    @Test("칸이 3보다 적어도 처음·점·마지막은 남긴다", arguments: [0, 1, 2])
    func items_칸매우적음_세칸(capacity: Int) {
        let items = IndexBarItem.items(keys: IndexKey.latinKeys, available: Self.all, capacity: capacity)

        #expect(items.count == 3)
    }

    @Test("섹션이 하나도 없으면 칸이 모자랄 때 비운다")
    func items_섹션없음_빈색인() {
        #expect(IndexBarItem.items(keys: IndexKey.latinKeys, available: [], capacity: 5).isEmpty)
    }

    @Test("남긴 키는 겹치지 않는다")
    func items_접기_키중복없음() {
        let keys = IndexBarItem.items(keys: IndexKey.latinKeys, available: Self.all, capacity: 25).compactMap { item in
            if case let .key(key) = item {
                key
            } else {
                nil
            }
        }

        #expect(Set(keys).count == keys.count)
    }

    @Test("높이에 들어가는 칸 수를 센다(칸 22 + 간격 2)", arguments: [
        (0.0, 0), (22.0, 1), (46.0, 2), (621.0, 25), (622.0, 26), (-10.0, 0),
    ])
    func capacity_높이_칸수(height: Double, expected: Int) {
        #expect(IndexBarOverlay.capacity(height: height) == expected)
    }

    // MARK: - VoiceOver 조절

    @Test("고른 키가 없으면 첫 키로 간다", arguments: [true, false])
    func adjacentKey_고른키없음_첫키(forward: Bool) {
        #expect(IndexBar.adjacentKey(to: nil, in: ["B", "M", "Z"], forward: forward) == "B")
    }

    @Test("앞뒤로 한 칸씩 옮긴다")
    func adjacentKey_고른키있음_한칸이동() {
        #expect(IndexBar.adjacentKey(to: "M", in: ["B", "M", "Z"], forward: true) == "Z")
        #expect(IndexBar.adjacentKey(to: "M", in: ["B", "M", "Z"], forward: false) == "B")
    }

    @Test("끝에서 더 가면 멈춘다")
    func adjacentKey_끝_nil() {
        #expect(IndexBar.adjacentKey(to: "Z", in: ["B", "M", "Z"], forward: true) == nil)
        #expect(IndexBar.adjacentKey(to: "B", in: ["B", "M", "Z"], forward: false) == nil)
    }

    @Test("고른 키가 목록에서 사라졌으면 첫 키로 간다")
    func adjacentKey_사라진키_첫키() {
        #expect(IndexBar.adjacentKey(to: "Q", in: ["B", "M", "Z"], forward: true) == "B")
    }
}
