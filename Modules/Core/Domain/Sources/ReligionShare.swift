//
//  ReligionShare.swift
//  Domain
//

/// 한 종교가 인구에서 차지하는 비율(0~100).
public struct ReligionShare: Sendable, Hashable {
    public let religion: Religion
    public let percent: Double

    public init(religion: Religion, percent: Double) {
        self.religion = religion
        self.percent = percent
    }
}
