//
//  PartOfTotalSnapshot.swift
//  Data
//

import Domain
import Foundation

/// `PartOfTotal` 의 저장 형식. 나라 상세와 세계 현황이 함께 쓴다.
///
/// 비율은 서버처럼 문자열로 저장한다. `JSONDecoder` 가 JSON 숫자의 `Decimal` 을 `Double` 을 거쳐 읽는 OS 버전이 있어
/// `12.3` 이 `12.300000000000001` 이 될 수 있기 때문이다.
struct PartOfTotalSnapshot: Codable, Sendable {
    let part: Int
    let total: Int
    /// `Decimal.description`(로케일과 무관하게 `.` 을 쓴다). 읽을 때는 `ServerValueParser.decimal` 로 해석한다.
    let percent: String

    init(_ value: PartOfTotal) {
        part = value.part
        total = value.total
        percent = value.percent.description
    }

    /// 비율을 해석하지 못하면 `nil`.
    func toDomain() -> PartOfTotal? {
        ServerValueParser.decimal(percent).map { PartOfTotal(part: part, total: total, percent: $0) }
    }
}
