//
//  LocalReminderSettingsRepository.swift
//  Data
//

import Diagnostics
import Domain
import Persistence

/// 기기 안 키-값 저장소(UserDefaults)에 기도 알림 설정을 두는 `ReminderSettingsRepository` 구현.
///
/// 보고 규칙: 저장값을 해석하지 못하면 `reportPersistenceFailure(_:)` 로 보고하고 기본값으로 읽는다.
/// 쓰기는 늘 설정 전체를 바꾸므로 읽기 실패와 관계없이 쓴다.
public struct LocalReminderSettingsRepository: ReminderSettingsRepository {
    private let store: any KeyValueStore
    private let reporter: any DiagnosticReporting

    public init(store: any KeyValueStore, reporter: any DiagnosticReporting) {
        self.store = store
        self.reporter = reporter
    }

    public func settings() -> ReminderSettings {
        do {
            return try store.value(for: SettingKeys.reminderSettings)
        } catch {
            reporter.reportPersistenceFailure(error)
            return SettingKeys.reminderSettings.defaultValue
        }
    }

    public func setSettings(_ settings: ReminderSettings) {
        do {
            try store.setValue(settings, for: SettingKeys.reminderSettings)
        } catch {
            // 이 값의 JSON 인코딩은 실제로 실패하지 않는다. 키 타입이 바뀌어도 빠뜨리지 않게 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }
}

private enum SettingKeys {
    static let reminderSettings = SettingKey<ReminderSettings>(name: "reminderSettings", defaultValue: .default)
}
