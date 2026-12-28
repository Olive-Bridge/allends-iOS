//
//  PrayerFormat.swift
//  MyPrayer
//

import DesignSystem
import Domain
import Foundation

/// 나의 기도 화면의 표시 형식.
enum PrayerFormat {
    /// 기도한 나라 비율(예: "11.7%").
    static func prayedPercent(_ summary: PrayerSummary) -> String {
        summary.prayedCountryFraction.formatted(
            .percent.precision(.fractionLength(0 ... 1)).locale(AppLocalization.locale)
        )
    }

    /// "23 / 197개국".
    static func prayedFraction(_ summary: PrayerSummary) -> String {
        fraction(prayed: summary.prayedCountryCount, total: summary.allCountryCount)
    }

    /// "10 / 31일".
    static func dayFraction(_ month: MonthlyPrayer) -> String {
        String(localized: "\(month.prayedDays) / \(month.dayCount)일", bundle: .localizedModule)
    }

    /// 그 달에 기도한 날의 비율(예: "32%").
    static func percent(_ month: MonthlyPrayer) -> String {
        month.fraction.formatted(.percent.precision(.fractionLength(0)).locale(AppLocalization.locale))
    }

    /// "2026년 12월". 줄 첫머리라 프랑스어처럼 달 이름을 소문자로 쓰는 언어도 대문자로 시작한다.
    static func monthTitle(_ month: MonthlyPrayer) -> String {
        month.month.formatted(monthStyle(locale: AppLocalization.locale))
    }

    /// 달의 날 수를 그레고리력으로 세므로 이름도 기기 달력(불기·일본력 등)이 아니라 그레고리력으로 쓴다.
    static func monthStyle(locale: Locale) -> Date.FormatStyle {
        Date.FormatStyle(
            locale: locale,
            calendar: Calendar(identifier: .gregorian),
            capitalizationContext: .beginningOfSentence
        )
        .year()
        .month(.wide)
    }

    /// "12 / 54개국". 대륙별 진행도에도 쓴다.
    static func fraction(prayed: Int, total: Int) -> String {
        String(localized: "\(prayed) / \(total)개국", bundle: .localizedModule)
    }
}
