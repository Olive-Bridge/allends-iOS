//
//  AppContainer+World.swift
//  AllEnds
//

import Domain
import Navigation
import SwiftUI
import World
import WorldInterface

extension AppContainer {
    /// World 탭의 루트 화면.
    ///
    /// 서버 연결 전이라 샘플을 넘긴다(기능 단계에서 바꾼다).
    func makeWorldView(router: any Routing) -> WorldView {
        WorldView(
            summary: .sample,
            countries: CountrySummary.samples,
            pinnedISO2s: CountrySummary.samplePinnedISO2s,
            router: router
        )
    }

    /// `WorldRoute` 를 화면으로 바꾼다. 어느 탭의 스택에서 push 되든 여기를 거친다.
    @ViewBuilder
    func makeView(for route: WorldRoute, router: any Routing) -> some View {
        switch route {
        case let .country(iso2):
            // 샘플에 없는 나라도 딥링크로 열리도록 대한민국 샘플에 그 iso2 를 넣어 쓴다.
            CountryDetailView(
                detail: CountryDetail.sample(iso2: iso2),
                isInitiallyPinned: CountrySummary.samplePinnedISO2s.contains(iso2),
                router: router
            )
        }
    }
}
