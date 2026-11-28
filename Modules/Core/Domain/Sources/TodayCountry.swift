//
//  TodayCountry.swift
//  Domain
//

/// 어느 날의 기도할 나라(`GET /v1/today`).
public struct TodayCountry: Hashable, Sendable {
    /// 요청한 기기 현지 날짜.
    public let date: LocalDate
    /// ISO 3166-1 alpha-2(대문자).
    public let iso2: String
    /// 순환 회차. 긴급 지정이면 `nil`.
    public let cycleNumber: Int?
    /// 관리자가 긴급 지정한 날인지.
    public let isOverride: Bool

    public init(date: LocalDate, iso2: String, cycleNumber: Int?, isOverride: Bool) {
        self.date = date
        self.iso2 = iso2
        self.cycleNumber = cycleNumber
        self.isOverride = isOverride
    }
}
