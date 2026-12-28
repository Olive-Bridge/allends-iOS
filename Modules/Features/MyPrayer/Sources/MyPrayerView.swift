//
//  MyPrayerView.swift
//  MyPrayer
//

import DesignSystem
import Domain
import MyPrayerInterface
import Navigation
import SwiftUI

/// 나의 기도 탭 첫 화면. 연속 기록, 기도한 날·이번 달, 기도한 나라, 기도 알림.
///
/// 다른 탭에서 기도했을 수 있으므로 나타날 때·앱이 다시 활성화될 때·날짜가 바뀔 때 기기 기록으로 요약을 다시 계산한다.
/// 같은 시점에 알림 권한도 다시 읽는다(iOS 설정에서 바꾸고 돌아올 수 있다).
public struct MyPrayerView: View {
    public init(viewModel: MyPrayerViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: MyPrayerViewModel
    private let router: any Routing

    public var body: some View {
        MyPrayerContent(summary: viewModel.summary, reminder: viewModel.reminder, router: router)
            .task { await viewModel.load() }
            // 자정을 넘기거나 다음 날 돌아오면 최근 7일 칸이 하루 밀리므로 다시 계산한다.
            .onDeviceDayRefresh { await viewModel.load() }
    }
}

/// 요약 값으로 그리는 본문. 미리보기가 ViewModel 없이 쓴다.
private struct MyPrayerContent: View {
    let summary: PrayerSummary
    let reminder: ReminderViewModel
    let router: any Routing

    @Environment(\.theme) private var theme

    /// 제목 위의 오늘 날짜("11월 27일 금요일"). 자정이 지나면 `onDeviceDayRefresh` 가 요약을 다시 읽어
    /// 화면이 다시 그려지므로 그때 날짜도 바뀐다.
    private var today: String {
        Date.now.formatted(.dateTime.month().day().weekday(.wide).locale(AppLocalization.locale))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                AppScreenHeader(eyebrow: today, title: String(localized: "나의 기도", bundle: .localizedModule))
                    .padding(.top, theme.spacing(\.sm))
                StreakCard(summary: summary)
                HStack(spacing: theme.spacing(\.md)) {
                    PrayerStatCard(
                        title: String(localized: "기도한 날", bundle: .localizedModule),
                        value: String(localized: "총 \(summary.totalDays)일", bundle: .localizedModule)
                    )
                    PrayerStatCard(
                        title: String(localized: "이번 달", bundle: .localizedModule),
                        value: String(localized: "\(summary.monthDays)일", bundle: .localizedModule),
                        detail: .init(title: String(localized: "월별 보기", bundle: .localizedModule)) {
                            router.push(MyPrayerRoute.monthlyPrayers)
                        }
                    )
                }
                .fixedSize(horizontal: false, vertical: true)
                PrayedCountriesCard(summary: summary) {
                    router.push(MyPrayerRoute.prayedCountries)
                }
                ReminderSection(viewModel: reminder)
                    .padding(.top, theme.spacing(\.sm))
                Text(String(localized: "기도 기록은 이 기기에만 저장됩니다.", bundle: .localizedModule))
                    .appText(\.footnote, color: \.textSecondary)
                    .padding(.vertical, theme.spacing(\.sm))
            }
            .appScreenPadding()
            // 알림 행이 늘고 줄면 섹션 아래 문구까지 함께 움직이도록 열 전체에 건다.
            // 바꾸기는 저장소를 거쳐 비동기로 끝나므로 값이 바뀔 때 애니메이션을 건다.
            .animation(.appSpring(), value: reminder.sectionLayout)
        }
        .background(theme.colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

#if DEBUG
    #Preview {
        NavigationStack {
            MyPrayerContent(
                summary: .sample,
                reminder: ReminderViewModel(controller: PreviewReminderController()),
                router: Router()
            )
        }
        .appPreview(padding: false)
    }
#endif
