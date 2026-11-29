//
//  ReminderSettingsRepository.swift
//  Domain
//

/// 기기에 두는 기도 알림 설정.
///
/// 읽기 실패는 구현이 보고하고 기본값(`ReminderSettings.default`)으로 둔다. 쓰기는 늘 설정 전체를 바꾼다.
public protocol ReminderSettingsRepository: Sendable {
    func settings() -> ReminderSettings
    func setSettings(_ settings: ReminderSettings)
}
