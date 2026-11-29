//
//  ReminderScheduling.swift
//  Domain
//

/// 기기의 로컬 알림 예약. 구현은 App 의 `UserNotificationReminderScheduler`(UNUserNotificationCenter)다.
///
/// 어떤 예약을 지우고 다시 만들지는 부르는 쪽(`ReminderCoordinator`)이 정한다. 이 타입은 시스템 호출만 옮긴다.
public protocol ReminderScheduling: Sendable {
    func authorization() async -> ReminderAuthorization
    /// 권한을 묻는다(알림·소리). 허용했으면 `true`. 이미 정해졌으면 묻지 않고 그 결과를 돌려준다.
    func requestAuthorization() async -> Bool
    /// 대기 중인 모든 예약의 식별자(기도 알림이 아닌 것도 포함).
    func pendingIdentifiers() async -> [String]
    func removePending(identifiers: [String])
    func add(_ request: ReminderRequest) async throws(ReminderSchedulingError)
}
