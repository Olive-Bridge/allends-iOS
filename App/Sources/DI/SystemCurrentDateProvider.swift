//
//  SystemCurrentDateProvider.swift
//  AllEnds
//

import Domain
import Foundation

/// 기기 시계와 지금 시간대로 오늘 날짜를 정하는 `CurrentDateProviding`.
///
/// 달력은 그레고리력으로 고정한다. 서버 날짜(`yyyy-MM-dd`)가 그레고리력이라, 기기 달력이 불기·일본력이면
/// `Calendar.current` 의 연도가 서버와 달라진다. 시간대는 부를 때마다 지금 값을 읽어 여행 중 바뀌어도 따라간다.
struct SystemCurrentDateProvider: CurrentDateProviding {
    func today() -> LocalDate {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return LocalDate(date: Date(), calendar: calendar)
    }

    func utcToday() -> LocalDate {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return LocalDate(date: Date(), calendar: calendar)
    }
}
