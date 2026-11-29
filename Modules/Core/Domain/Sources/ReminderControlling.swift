//
//  ReminderControlling.swift
//  Domain
//

/// 기도 알림 화면이 쓰는 설정·권한 제어. 구현은 App 의 `ReminderCoordinator` 다.
///
/// 설정을 바꾸면 구현이 저장하고 예약을 다시 맞춘다. 화면은 예약을 모른다.
@MainActor
public protocol ReminderControlling: AnyObject {
    /// 저장된 알림 설정.
    func settings() -> ReminderSettings
    /// 지금 알림 권한. iOS 설정에서 바뀔 수 있어 화면이 나타날 때마다 읽는다.
    func authorization() async -> ReminderAuthorization
    /// 권한을 묻고 그 뒤의 상태를 돌려준다. 이미 정해졌으면 묻지 않는다.
    func requestAuthorization() async -> ReminderAuthorization
    /// 설정을 저장하고 예약을 다시 맞춘다.
    func updateSettings(_ settings: ReminderSettings) async
}
