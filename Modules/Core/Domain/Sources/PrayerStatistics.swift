//
//  PrayerStatistics.swift
//  Domain
//

import Foundation

/// 기도 기록으로 나의 기도 탭의 수치를 계산한다. 상태가 없는 순수 함수다.
public enum PrayerStatistics {
    /// 나의 기도 탭의 요약.
    ///
    /// - 연속 기록은 오늘부터 거꾸로 센다. 오늘 기록이 없으면(아직 기도하기 전) 어제부터 센다.
    /// - 최근 7일에서 첫 기록보다 앞선 날은 `beforeStart` 다. 오늘은 기도 전이면 늘 `notPrayed` 다.
    /// - Parameters:
    ///   - today: 기기 현지 오늘 날짜.
    ///   - allCountryCount: 기도한 나라 비율의 분모.
    ///   - calendar: `PrayerSummary.today` 를 시각으로 바꿀 달력(기기 시간대).
    public static func summary(
        records: [PrayerRecord],
        today: LocalDate,
        allCountryCount: Int,
        calendar: Calendar
    ) -> PrayerSummary {
        let unique = Set(records)
        let days = Set(unique.map(\.date))
        return PrayerSummary(
            streakDays: streak(days: days, today: today),
            recentDays: recentDays(days: days, today: today),
            today: date(for: today, calendar: calendar),
            totalDays: days.count,
            totalCount: unique.count,
            prayedCountryCount: Set(unique.map(\.iso2)).count,
            allCountryCount: allCountryCount
        )
    }

    /// 나라별 기도 횟수와 마지막 기도 날. 마지막 기도 날이 늦은 순, 같으면 나라 코드 순이다.
    public static func prayedCountries(records: [PrayerRecord], calendar: Calendar) -> [PrayedCountry] {
        let byCountry = Dictionary(grouping: Set(records), by: \.iso2)
        let rows: [(iso2: String, count: Int, last: LocalDate)] = byCountry.compactMap { iso2, records in
            guard let last = records.map(\.date).max() else { return nil }
            return (iso2, records.count, last)
        }
        return rows
            .sorted { $0.last != $1.last ? $0.last > $1.last : $0.iso2 < $1.iso2 }
            .map { PrayedCountry(iso2: $0.iso2, count: $0.count, lastPrayedAt: date(for: $0.last, calendar: calendar)) }
    }

    private static func streak(days: Set<LocalDate>, today: LocalDate) -> Int {
        var day = days.contains(today) ? today : today.adding(days: -1)
        var count = 0
        while days.contains(day) {
            count += 1
            day = day.adding(days: -1)
        }
        return count
    }

    private static func recentDays(days: Set<LocalDate>, today: LocalDate) -> [PrayerDayStatus] {
        let first = days.min()
        return (0 ..< Constant.recentDayCount).reversed().map { offset in
            let day = today.adding(days: -offset)
            if days.contains(day) {
                return .prayed
            }
            if day == today {
                return .notPrayed
            }
            guard let first, first <= day else { return .beforeStart }
            return .notPrayed
        }
    }

    /// `day` 의 정오. 자정이 없는 시간대(일광 절약 시간 시작)에서도 같은 날짜에 머문다.
    private static func date(for day: LocalDate, calendar: Calendar) -> Date {
        let components = DateComponents(year: day.year, month: day.month, day: day.day, hour: Constant.noon)
        guard let date = calendar.date(from: components) else {
            preconditionFailure("달력이 날짜를 만들지 못했다: \(day.string)")
        }
        return date
    }

    private enum Constant {
        /// 연속 기록 카드의 칸 수.
        static let recentDayCount = 7
        static let noon = 12
    }
}
