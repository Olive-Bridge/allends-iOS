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

    /// 기능 단계에서 기기 기록으로 옮긴다. 지금은 저장하지 않는다.
    @State private var isPrayed = false
    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase

    public var body: some View {
        content
            .toolbar(.hidden, for: .navigationBar)
            // 앱 언어가 바뀌면 루트의 locale 이 바뀌므로 그 언어로 다시 읽는다.
            .task(id: locale.identifier) { await viewModel.load() }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                Task { await viewModel.load() }
            }
            // 자정 알림은 어느 스레드에서 올지 정해져 있지 않다. 비동기 시퀀스로 받아 이 작업(메인 액터)에서 읽는다.
            .task {
                for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged) {
                    await viewModel.load()
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            AppLoadingView()
        case let .loaded(detail, date):
            CountryProfileView(detail: detail, todayDate: Self.displayDate(for: date))
                .safeAreaInset(edge: .bottom) {
                    PrayButtonBar(countryName: detail.displayName(locale: locale), isPrayed: isPrayed) {
                        isPrayed = true
                    }
                }
        case .failed:
            AppStatusView.offline { Task { await viewModel.load() } }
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
