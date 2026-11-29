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
///
/// 다른 탭에서 기도했을 수 있으므로 나타날 때·앱이 다시 활성화될 때·날짜가 바뀔 때 기기 기록으로 요약을 다시 계산한다.
public struct MyPrayerView: View {
    public init(viewModel: MyPrayerViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: MyPrayerViewModel
    private let router: any Routing

    public var body: some View {
        MyPrayerContent(summary: viewModel.summary, router: router)
            .task { await viewModel.load() }
            // 자정을 넘기거나 다음 날 돌아오면 최근 7일 칸이 하루 밀리므로 다시 계산한다.
            .onDeviceDayRefresh { await viewModel.load() }
    }
}

/// 요약 값으로 그리는 본문. 미리보기가 ViewModel 없이 쓴다.
private struct MyPrayerContent: View {
    let summary: PrayerSummary
    let router: any Routing

    @Environment(\.theme) private var theme

    var body: some View {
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

#if DEBUG
    #Preview {
        NavigationStack {
            MyPrayerContent(summary: .sample, router: Router())
        }
        .appPreview(padding: false)
    }
#endif
