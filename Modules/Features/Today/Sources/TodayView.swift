//
//  TodayView.swift
//  Today
//

import CountryProfile
import DesignSystem
import Domain
import Foundation
import Navigation
import SwiftUI

/// 오늘 탭 첫 화면. 오늘의 나라 10개 항목과 하단 기도 버튼.
///
/// 사진이 화면 맨 위에 붙도록 내비게이션 바를 숨긴다.
/// 나타날 때, 앱으로 돌아올 때, 자정이 지날 때 오늘의 나라를 다시 읽는다.
public struct TodayView: View {
    public init(viewModel: TodayViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: TodayViewModel
    /// 오늘 화면에서 다른 곳으로 이동할 때 쓴다. 지금은 이동하는 곳이 없다.
    private let router: any Routing

    /// 기도를 저장하지 못했을 때의 알림.
    @State private var toast: AppToast?
    @Environment(\.locale) private var locale

    public var body: some View {
        content
            .toolbar(.hidden, for: .navigationBar)
            .appToast($toast)
            // 앱 언어가 바뀌면 루트의 locale 이 바뀌므로 그 언어로 다시 읽는다.
            .task(id: locale.identifier) { await viewModel.load() }
            // 자정을 넘기거나 다음 날 돌아오면 오늘의 나라·기도 여부가 바뀌므로 다시 읽는다.
            .onDeviceDayRefresh { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            AppLoadingView()
        case let .loaded(detail, date):
            CountryProfileView(detail: detail, todayDate: Self.displayDate(for: date))
                .safeAreaInset(edge: .bottom) {
                    PrayButtonBar(countryName: detail.displayName(locale: locale), isPrayed: viewModel.isPrayed) {
                        pray()
                    }
                }
        case .failed:
            AppStatusView.offline { Task { await viewModel.load() } }
        }
    }

    /// 기도를 남긴다. 완료 표시로 바뀌면 포커스가 옮겨지므로 VoiceOver 로 완료를 알린다.
    private func pray() {
        do {
            try viewModel.pray()
            // 날짜가 막 바뀐 틈이면 남기지 않으므로, 기도한 상태가 됐을 때만 알린다.
            guard viewModel.isPrayed else { return }
            AccessibilityNotification.Announcement(String(localized: "기도했어요", bundle: .localizedModule)).post()
        } catch {
            // Repository 가 보고했다. 버튼은 그대로 두어 다시 누를 수 있게 한다.
            toast = .error(String(localized: "기도를 저장하지 못했어요", bundle: .localizedModule))
        }
    }

    /// 캡슐에 보일 날짜. 기기 달력으로 그 날 정오를 만든다(시간대 경계에서 날짜가 밀리지 않게).
    private static func displayDate(for date: LocalDate) -> Date? {
        Calendar.current.date(
            from: DateComponents(year: date.year, month: date.month, day: date.day, hour: DisplayDate.hour)
        )
    }
}

private enum DisplayDate {
    static let hour = 12
}
