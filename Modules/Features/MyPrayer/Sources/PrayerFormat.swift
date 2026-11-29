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
        summary.prayedCountryFraction.formatted(.percent.precision(.fractionLength(0 ... 1)).locale(AppLocalization.locale))
    }

    /// "23 / 197개국".
    static func prayedFraction(_ summary: PrayerSummary) -> String {
        String(localized: "\(summary.prayedCountryCount) / \(summary.allCountryCount)개국", bundle: .localizedModule)
    }
}
