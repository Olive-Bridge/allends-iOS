//
//  ReligionShare.swift
//  Domain
//

import Foundation

/// 종교 하나의 인구 비율.
public struct ReligionShare: Hashable, Sendable {
    public let religion: Religion
    /// 백분율(0~100).
    public let percent: Decimal

    public init(religion: Religion, percent: Decimal) {
        self.religion = religion
        self.percent = percent
    }
}
