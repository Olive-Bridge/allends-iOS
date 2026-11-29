//
//  DeepLinkGate.swift
//  AllEnds
//

/// 딥링크를 지금 열어도 되는지 판단한다.
///
/// 거부한 링크는 `AppRouter` 가 보류하므로, 조건이 풀린 뒤 `AppRouter.resumePending()` 을 부르면 이어서 열린다.
/// 앱은 `AppGateDeepLinkGate` 를 쓴다. 인증이 필요한 목적지가 생기면 로그인 상태도 함께 본다.
@MainActor
protocol DeepLinkGate {
    func canOpen(_ link: DeepLink) -> Bool
}

/// 모든 링크를 허용한다. 게이트와 관계없는 라우터 테스트가 쓴다.
struct AllowAllDeepLinkGate: DeepLinkGate {
    func canOpen(_: DeepLink) -> Bool {
        true
    }
}
