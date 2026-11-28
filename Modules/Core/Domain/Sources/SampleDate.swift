//
//  SampleDate.swift
//  Domain
//

import Foundation

/// 샘플 데이터의 고정 날짜와 주소. 시계에 의존하지 않도록 날짜를 직접 만든다.
///
/// 기능 단계에서 샘플과 함께 지운다.
enum SampleDate {
    static func make(year: Int, month: Int, day: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZoneIdentifier) ?? .current
        let components = DateComponents(year: year, month: month, day: day, hour: noon)
        return calendar.date(from: components) ?? .distantPast
    }

    static func localDate(year: Int, month: Int, day: Int) -> LocalDate {
        guard let date = LocalDate(year: year, month: month, day: day) else {
            preconditionFailure("샘플 날짜가 달력에 없다: \(year)-\(month)-\(day)")
        }
        return date
    }

    /// 수치 출처 링크. 서버는 `attribution.url` 로 준다.
    static var joshuaProjectURL: URL {
        guard let url = URL(string: joshuaProjectAddress) else {
            preconditionFailure("샘플 주소가 올바르지 않다: \(joshuaProjectAddress)")
        }
        return url
    }

    private static let timeZoneIdentifier = "Asia/Seoul"
    /// 시간대가 달라도 날짜가 바뀌지 않도록 정오로 둔다.
    private static let noon = 12
    private static let joshuaProjectAddress = "https://joshuaproject.net"
}
