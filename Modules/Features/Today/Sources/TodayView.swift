//
//  TodayView.swift
//  Today
//

import CountryProfile
import DesignSystem
import Domain
import Navigation
import SwiftUI

/// 오늘 탭 첫 화면. 오늘의 나라 10개 항목과 하단 기도 버튼.
///
/// 사진이 화면 맨 위에 붙도록 내비게이션 바를 숨긴다.
public struct TodayView: View {
    /// - Parameter today: 캡슐에 보일 날짜. 기본값은 지금이다.
    public init(detail: CountryDetail, today: Date = .now, router: any Routing) {
        self.detail = detail
        self.today = today
        self.router = router
    }

    private let detail: CountryDetail
    private let today: Date
    /// 오늘 화면에서 다른 곳으로 이동할 때 쓴다. 지금은 이동하는 곳이 없다.
    private let router: any Routing

    /// 기능 단계에서 기기 기록으로 옮긴다. 지금은 저장하지 않는다.
    @State private var isPrayed = false

    public var body: some View {
        CountryProfileView(detail: detail, todayDate: today)
            .safeAreaInset(edge: .bottom) {
                PrayButtonBar(countryName: detail.displayName, isPrayed: isPrayed) {
                    isPrayed = true
                }
            }
            .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        TodayView(detail: .sample, router: Router())
    }
    .appPreview(padding: false)
}
