//
//  UnreachedStat.swift
//  Domain
//

/// "부분 / 전체" 와 그 비율. 미전도 인구, 미전도 종족 등에 같이 쓴다.
public struct UnreachedStat: Sendable, Hashable {
    /// 0~100.
    public let percent: Double
    public let part: Int
    public let total: Int

    public init(percent: Double, part: Int, total: Int) {
        self.percent = percent
        self.part = part
        self.total = total
    }
}
