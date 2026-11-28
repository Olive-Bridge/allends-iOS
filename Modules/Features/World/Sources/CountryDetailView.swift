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
public struct CountryDetailView: View {
    /// - Parameter isInitiallyPinned: 세계 목록에서 이미 고정한 나라면 true. 툴바 핀의 처음 모양이다.
    public init(detail: CountryDetail, isInitiallyPinned: Bool = false, router: any Routing) {
        self.detail = detail
        self.router = router
        _isPinned = State(initialValue: isInitiallyPinned)
    }

    private let detail: CountryDetail
    /// 상세에서 다른 곳으로 이동할 때 쓴다. 지금은 이동하는 곳이 없다.
    private let router: any Routing

    /// 기능 단계에서 기기 기록·고정 저장소로 옮긴다. 지금은 저장하지 않는다.
    @State private var isPrayed = false
    @State private var isPinned: Bool

    public var body: some View {
        CountryProfileView(detail: detail, todayDate: nil)
            .safeAreaInset(edge: .bottom) {
                PrayButtonBar(countryName: detail.displayName, isPrayed: isPrayed) {
                    isPrayed = true
                }
            }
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
    }
}

#Preview {
    NavigationStack {
        CountryDetailView(detail: .sample, router: Router())
    }
    .appPreview(padding: false)
}
