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
    ///   - calendar: `PrayerSummary.today` 를 시각으로 바꿀 달력. 시간대만 쓴다.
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
            monthDays: days.count { $0.year == today.year && $0.month == today.month },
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

    /// 대륙별 진행도. `Continent` 순서이고, 대륙을 모르는 나라는 맨 뒤에 묶는다. 나라가 없는 대륙은 뺀다.
    ///
    /// - Parameter countries: 앱이 다루는 전체 나라 목록. 목록에 없는 나라의 기록은 세지 않는다.
    public static func continentProgress(
        records: [PrayerRecord],
        countries: [CountrySummary]
    ) -> [ContinentProgress] {
        let prayed = Set(records.map(\.iso2))
        let byContinent = Dictionary(grouping: countries, by: \.continent)
        let order: [Continent?] = Continent.allCases + [nil]
        return order.compactMap { continent in
            guard let members = byContinent[continent] else { return nil }
            return ContinentProgress(
                continent: continent,
                totalCount: members.count,
                remainingISO2s: members.map(\.iso2).filter { !prayed.contains($0) }
            )
        }
    }

    /// 월별로 기도한 날 수. 첫 기록이 있는 달부터 이번 달까지이고 최근 달이 먼저다.
    ///
    /// 사이에 기도하지 않은 달은 0일로 넣는다. 기록이 없으면 이번 달만 준다.
    /// 설치한 날은 저장하지 않으므로 첫 기록을 시작으로 본다(최근 7일의 `beforeStart` 와 같은 기준).
    public static func monthlyPrayers(
        records: [PrayerRecord],
        today: LocalDate,
        calendar: Calendar
    ) -> [MonthlyPrayer] {
        let byMonth = Dictionary(grouping: Set(records.map(\.date)), by: firstDay(ofMonthContaining:))
        let current = firstDay(ofMonthContaining: today)
        let start = byMonth.keys.min() ?? current
        var months: [MonthlyPrayer] = []
        var month = current
        repeat {
            let lastDay = lastDay(ofMonthStarting: month)
            months.append(MonthlyPrayer(
                month: date(for: month, calendar: calendar),
                prayedDays: byMonth[month]?.count ?? 0,
                dayCount: lastDay.day
            ))
            month = firstDay(ofMonthContaining: month.adding(days: -1))
        } while month >= start
        return months
    }

    private static func firstDay(ofMonthContaining day: LocalDate) -> LocalDate {
        day.adding(days: 1 - day.day)
    }

    private static func lastDay(ofMonthStarting firstDay: LocalDate) -> LocalDate {
        // 1일에서 31일 뒤는 늘 다음 달이다.
        self.firstDay(ofMonthContaining: firstDay.adding(days: Constant.longestMonthDayCount)).adding(days: -1)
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
    ///
    /// `LocalDate` 는 그레고리력이라 `calendar` 에서는 시간대만 쓴다. 기기 달력이 불기·일본력이면
    /// 그 달력이 연도를 다르게 읽어 날짜가 어긋난다.
    private static func date(for day: LocalDate, calendar: Calendar) -> Date {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let components = DateComponents(year: day.year, month: day.month, day: day.day, hour: Constant.noon)
        guard let date = gregorian.date(from: components) else {
            preconditionFailure("달력이 날짜를 만들지 못했다: \(day.string)")
        }
        return date
    }

    private enum Constant {
        /// 연속 기록 카드의 칸 수.
        static let recentDayCount = 7
        static let longestMonthDayCount = 31
        static let noon = 12
    }
}
