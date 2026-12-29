//
//  CountryDetailView.swift
//  World
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SwiftUI

/// 국가 상세. 오늘의 나라와 같은 10개 항목에 툴바의 공유·핀 버튼과 맨 아래의 기도 버튼을 더한다.
///
/// 사진 위로 내비게이션 바가 겹친다(바 배경은 투명하고 뒤로 버튼만 보인다).
/// 나타날 때와 앱 언어가 바뀔 때 저장본 → 서버 순으로 읽는다.
public struct CountryDetailView: View {
    public init(viewModel: CountryDetailViewModel, router: any Routing) {
        _viewModel = State(initialValue: viewModel)
        self.router = router
    }

    @State private var viewModel: CountryDetailViewModel
    /// 상세에서 다른 곳으로 이동할 때 쓴다. 지금은 이동하는 곳이 없다.
    private let router: any Routing

    /// 기도를 저장하지 못했을 때의 알림.
    @State private var toast: AppToast?
    @Environment(\.locale) private var locale

    public var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                // 나라를 읽어 온 뒤에만 공유할 수 있다.
                if case let .loaded(detail) = viewModel.state {
                    ToolbarItem(placement: .topBarTrailing) {
                        CountryShareButton(iso2: detail.iso2, placement: .toolbar)
                    }
                }
                // 없는 나라가 고정 목록에 저장되지 않게 한다.
                if viewModel.state != .notFound {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            viewModel.togglePin()
                        } label: {
                            Image(PinStyle.icon(isPinned: viewModel.isPinned)).photoToolbarIcon()
                        }
                        .accessibilityLabel(PinStyle.actionTitle(isPinned: viewModel.isPinned))
                    }
                }
            }
            .appToast($toast)
            // 앱 언어가 바뀌면 루트의 locale 이 바뀌므로 그 언어로 다시 읽는다.
            .task(id: locale.identifier) { await viewModel.load() }
            // 다음 날이 되면 오늘 다시 기도할 수 있어야 하므로 기기 상태만 다시 읽는다.
            .onDeviceDayRefresh { viewModel.refreshDeviceState() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            AppLoadingView()
        case let .loaded(detail):
            CountryProfileView(detail: detail, todayDate: nil) {
                PrayButton(countryName: detail.displayName(locale: locale), isPrayed: viewModel.isPrayed) {
                    pray()
                }
            }
        case .notFound:
            // 다시 시도해도 같으므로 버튼을 두지 않는다.
            AppStatusView(
                icon: .search,
                title: String(localized: "나라를 찾을 수 없어요", bundle: .localizedModule),
                message: String(localized: "주소가 바뀌었거나 잘못되었어요.", bundle: .localizedModule)
            )
        case .failed:
            AppStatusView.offline { Task { await viewModel.load() } }
        }
    }

    /// 기도를 남긴다. 완료 표시로 바뀌면 포커스가 옮겨지므로 VoiceOver 로 완료를 알린다.
    private func pray() {
        do {
            try viewModel.pray()
            AccessibilityNotification.Announcement(String(localized: "기도했어요", bundle: .localizedModule)).post()
        } catch {
            // Repository 가 보고했다. 버튼은 그대로 두어 다시 누를 수 있게 한다.
            toast = .error(String(localized: "기도를 저장하지 못했어요", bundle: .localizedModule))
        }
    }
}
