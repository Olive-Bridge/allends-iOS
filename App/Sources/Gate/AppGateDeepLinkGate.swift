//
//  AppGateDeepLinkGate.swift
//  AllEnds
//

/// 앱 전체를 막는 화면(강제 업데이트·닫을 수 없는 공지)이 있는 동안 링크를 미룬다.
///
/// 저장된 설정으로 처음 판정하기 전에도 미룬다. 콜드 스타트에 탭한 푸시가 강제 업데이트 아래에서 열리지 않게 한다.
/// 막을지는 `AppDelegate.gateDidChange(to:)` 가 정하고, 풀린 뒤 미룬 링크를 여는 것도 거기서 한다.
@MainActor
final class AppGateDeepLinkGate: DeepLinkGate {
    var isBlocking = true

    func canOpen(_: DeepLink) -> Bool {
        !isBlocking
    }
}
