//
//  View+AppDestinations.swift
//  AllEnds
//

import Navigation
import SwiftUI

extension View {
    /// 앱의 모든 Route → 화면 매핑. 스택 루트에 한 번만 붙인다.
    ///
    /// 스택 원소는 모두 `AppRoute` 이므로 등록은 하나다. 피처를 추가하면
    /// `AppContainer.makeView(for:router:)` 의 분기를 늘린다.
    ///
    /// - Parameter router: 이 스택이 속한 문맥의 `Routing`. push 된 화면도 같은 문맥에서 이동한다.
    func appDestinations(_ container: AppContainer, router: any Routing) -> some View {
        navigationDestination(for: AppRoute.self) { route in
            RouteDestination(route: route, container: container, router: router)
        }
    }
}

/// push 된 화면 하나.
///
/// 링크는 스택을 통째로 바꾼다. 같은 깊이에서 Route 만 바뀌면 SwiftUI 가 이전 화면의 상태(뷰모델)를 그대로 써서
/// 이전 나라가 남으므로, Route 마다 다른 화면으로 다룬다. `navigationDestination` 클로저에서 바로 `.id` 를 붙이면
/// 듣지 않아 뷰로 한 겹 감싼다.
private struct RouteDestination: View {
    let route: AppRoute
    let container: AppContainer
    let router: any Routing

    var body: some View {
        container.makeView(for: route, router: router)
            .id(route)
    }
}
