//
//  DeviceDayRefreshModifier.swift
//  DesignSystem
//

import SwiftUI

/// 앱이 다시 활성화될 때와 기기 날짜가 바뀔 때(자정) `action` 을 부른다.
///
/// 오늘 날짜에 따라 달라지는 화면(오늘의 나라, 기도 여부, 최근 7일)이 하루 밀리지 않게 한다.
/// 다시 읽을 시점을 더하려면(예: 시간대 변경) 여기 한 곳만 고친다.
private struct DeviceDayRefreshModifier: ViewModifier {
    let action: @MainActor () async -> Void

    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                Task { await action() }
            }
            // 자정 알림은 어느 스레드에서 올지 정해져 있지 않다. 비동기 시퀀스로 받아 이 작업(메인 액터)에서 부른다.
            .task {
                for await _ in NotificationCenter.default.notifications(named: .NSCalendarDayChanged) {
                    await action()
                }
            }
    }
}

public extension View {
    /// 앱이 다시 활성화될 때와 기기 날짜가 바뀔 때 `action` 을 부른다. 나타날 때는 부르지 않는다(`.task` 로 따로 건다).
    func onDeviceDayRefresh(_ action: @escaping @MainActor () async -> Void) -> some View {
        modifier(DeviceDayRefreshModifier(action: action))
    }
}
