//
//  IndexBarItem.swift
//  World
//

/// 색인 바의 한 칸. 키가 다 들어가지 않으면 사이사이 키를 점으로 접는다(UIKit 표 색인과 같은 방식).
enum IndexBarItem: Hashable, Identifiable {
    case key(String)
    /// 접힌 키들의 자리. 값은 누르면 갈 키(접힌 키의 가운데)다.
    case fold(String)

    var id: Self {
        self
    }

    /// `capacity` 칸 안에 들어가게 색인을 만든다.
    ///
    /// 1. 키가 다 들어가면 그대로 둔다(섹션이 없는 키는 흐리게 보인다).
    /// 2. 아니면 섹션이 없는 키를 뺀다. 그것으로 들어가면 섹션이 있는 키만 보인다.
    /// 3. 그래도 넘치면 섹션이 있는 키 가운데 처음과 마지막을 남기고, 고르게 띄운 키 사이에 점을 하나씩 둔다.
    ///    남은 키는 모두 누를 수 있고, 점을 누르면 그 사이에 접힌 키로 간다.
    ///
    /// 칸이 3보다 적어도 처음·점·마지막 세 칸은 남긴다.
    static func items(keys: [String], available: Set<String>, capacity: Int) -> [IndexBarItem] {
        guard keys.count > capacity else { return keys.map(IndexBarItem.key) }
        let candidates = keys.filter(available.contains)
        guard candidates.count > max(capacity, Layout.minimumSlots) else { return candidates.map(IndexBarItem.key) }
        // 키·점·키·…·키 로 홀수 칸을 쓴다.
        let slots = max(Layout.minimumSlots, capacity.isMultiple(of: Layout.pair) ? capacity - 1 : capacity)
        let kept = (slots + 1) / Layout.pair
        let last = candidates.count - 1
        var items: [IndexBarItem] = []
        var previous: Int?
        for index in 0 ..< kept {
            // 반올림해 고르게 띄운다.
            let position = (index * last + (kept - 1) / Layout.pair) / (kept - 1)
            if let previous, position - previous > 1 {
                let hidden = previous + 1 ..< position
                items.append(.fold(candidates[hidden.lowerBound + (hidden.count - 1) / Layout.pair]))
            }
            items.append(.key(candidates[position]))
            previous = position
        }
        return items
    }
}

private enum Layout {
    static let minimumSlots = 3
    /// 키 하나와 그 뒤 점 하나.
    static let pair = 2
}
