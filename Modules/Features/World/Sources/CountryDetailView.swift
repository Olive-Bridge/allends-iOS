//
//  CountryDetailView.swift
//  World
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SwiftUI

/// 국가 상세. 오늘의 나라와 같은 10개 항목에 툴바 핀 버튼과 하단 기도 버튼을 더한다.
///
/// 사진 위로 내비게이션 바가 겹친다(바 배경은 투명하고 뒤로 버튼만 보인다).
/// 나타날 때와 앱 언어가 바뀔 때 저장본 → 서버 순으로 읽는다.
public struct CountryDetailView: View {
    /// - Parameter isInitiallyPinned: 세계 목록에서 이미 고정한 나라면 true. 툴바 핀의 처음 모양이다.
    public init(viewModel: CountryDetailViewModel, isInitiallyPinned: Bool = false, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
        _isPinned = State(initialValue: isInitiallyPinned)
    }

    @State private var viewModel: CountryDetailViewModel
    /// 상세에서 다른 곳으로 이동할 때 쓴다. 지금은 이동하는 곳이 없다.
    private let router: any Routing

    /// 기능 단계에서 기기 기록·고정 저장소로 옮긴다. 지금은 저장하지 않는다.
    @State private var isPrayed = false
    @State private var isPinned: Bool
    @Environment(\.locale) private var locale

    public var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPinned.toggle()
                    } label: {
                        Image(systemName: PinStyle.symbol(isPinned: isPinned))
                    }
                    .accessibilityLabel(PinStyle.actionTitle(isPinned: isPinned))
                }
            }
            // 앱 언어가 바뀌면 루트의 locale 이 바뀌므로 그 언어로 다시 읽는다.
            .task(id: locale.identifier) { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            AppLoadingView()
        case let .loaded(detail):
            CountryProfileView(detail: detail, todayDate: nil)
                .safeAreaInset(edge: .bottom) {
                    PrayButtonBar(countryName: detail.displayName(locale: locale), isPrayed: isPrayed) {
                        isPrayed = true
                    }
                }
        case .failed:
            AppStatusView.offline { Task { await viewModel.load() } }
        }
    }
}
