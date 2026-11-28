//
//  PartOfTotal.swift
//  Domain
//

import Foundation

/// 전체 중 일부와 그 비율. 예: 미전도 종족 수 / 전체 종족 수.
public struct PartOfTotal: Hashable, Sendable {
    public let part: Int
    public let total: Int
    /// 백분율(0~100). 서버가 계산한 값을 그대로 쓴다.
    public let percent: Decimal

    public init(part: Int, total: Int, percent: Decimal) {
        self.part = part
        self.total = total
        self.percent = percent
    }
}
