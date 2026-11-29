//
//  PrayerSummary+Sample.swift
//  Domain
//

#if DEBUG
    /// 기기 기록의 대역이다.
    /// Debug 빌드에만 있다(미리보기·데모 앱·테스트용). Release 앱에는 들어가지 않는다.
    public extension PrayerSummary {
        /// 디자인 시안 `MyPrayer` 대지의 값이다.
        static let sample = PrayerSummary(
            streakDays: 7,
            recentDays: Array(repeating: .prayed, count: 7),
            today: SampleDate.make(year: 2026, month: 11, day: 27),
            totalDays: 42,
            totalCount: 58,
            prayedCountryCount: 23,
            allCountryCount: 197
        )

        /// 오늘 처음 설치하고 아직 기도하지 않은 상태. 미리보기용이다.
        static let sampleFirstDay = PrayerSummary(
            streakDays: 0,
            recentDays: Array(repeating: .beforeStart, count: 6) + [.notPrayed],
            today: SampleDate.make(year: 2026, month: 11, day: 27),
            totalDays: 0,
            totalCount: 0,
            prayedCountryCount: 0,
            allCountryCount: 197
        )
    }
#endif
