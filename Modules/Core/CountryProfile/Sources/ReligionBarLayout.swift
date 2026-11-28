//
//  ReligionBarLayout.swift
//  CountryProfile
//

import CoreGraphics

/// 종교 비율 막대의 칸 폭 계산.
nonisolated enum ReligionBarLayout {
    /// 칸마다 최소 폭을 먼저 주고, 남은 폭을 나머지 칸에 비율대로 나눈다.
    ///
    /// 비율 합이 0 이면 균등하게 나눈다. 칸 사이 간격은 `total` 에서 먼저 뺀다.
    static func widths(percents: [Double], total: CGFloat, gap: CGFloat, minimum: CGFloat) -> [CGFloat] {
        guard !percents.isEmpty else { return [] }
        let available = max(0, total - gap * CGFloat(percents.count - 1))
        let sum = percents.reduce(0, +)
        guard sum > 0 else {
            return percents.map { _ in available / CGFloat(percents.count) }
        }
        let raw = percents.map { available * CGFloat($0 / sum) }
        let small = Set(raw.indices.filter { raw[$0] < minimum })
        let reserved = CGFloat(small.count) * minimum
        let largeSum = raw.indices.filter { !small.contains($0) }.reduce(0) { $0 + raw[$1] }
        let scale = largeSum > 0 ? max(0, available - reserved) / largeSum : 0
        return raw.indices.map { small.contains($0) ? minimum : raw[$0] * scale }
    }
}
