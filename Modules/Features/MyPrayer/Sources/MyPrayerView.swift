//
//  MyPrayerView.swift
//  MyPrayer
//

import DesignSystem
import Domain
import MyPrayerInterface
import Navigation
import SwiftUI

/// 나의 기도 탭 첫 화면. 연속 기록, 기도한 날·횟수, 기도한 나라, 기도 알림.
public struct MyPrayerView: View {
    public init(summary: PrayerSummary, router: any Routing) {
        self.summary = summary
        self.router = router
    }

    private let summary: PrayerSummary
    private let router: any Routing

    @Environment(\.theme) private var theme

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                Text(String(localized: "나의 기도", bundle: .module))
                    .appText(\.display, color: \.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, theme.spacing(\.sm))
                StreakCard(summary: summary)
                HStack(spacing: theme.spacing(\.md)) {
                    PrayerStatCard(
                        title: String(localized: "기도한 날", bundle: .module),
                        value: String(localized: "총 \(summary.totalDays)일", bundle: .module)
                    )
                    PrayerStatCard(
                        title: String(localized: "총 기도 횟수", bundle: .module),
                        value: String(localized: "총 \(summary.totalCount)번", bundle: .module)
                    )
                }
                PrayedCountriesCard(summary: summary) {
                    router.push(MyPrayerRoute.prayedCountries)
                }
                ReminderSection()
                    .padding(.top, theme.spacing(\.sm))
                Text(String(localized: "기도 기록은 이 기기에만 저장됩니다.", bundle: .module))
                    .appText(\.footnote, color: \.textSecondary)
                    .padding(.vertical, theme.spacing(\.sm))
            }
            .appScreenPadding()
            .appReadableWidth()
        }
        .background(theme.colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        MyPrayerView(summary: .sample, router: Router())
    }
    .appPreview(padding: false)
}
