//
//  StubReminderController.swift
//  DomainTesting
//

import Domain

/// 메모리에 설정과 권한을 두는 `ReminderControlling`. 권한을 물으면 `grantsOnRequest` 대로 정한다.
@MainActor
public final class StubReminderController: ReminderControlling {
    public private(set) var storedSettings: ReminderSettings
    public var currentAuthorization: ReminderAuthorization
    /// 권한을 물었을 때 허용할지.
    public var grantsOnRequest: Bool
    /// `requestAuthorization()` 을 부른 횟수.
    public private(set) var requestCount = 0
    /// `updateSettings(_:)` 로 받은 설정(순서대로).
    public private(set) var updates: [ReminderSettings] = []

    public init(
        settings: ReminderSettings = .sampleFull,
        authorization: ReminderAuthorization = .authorized,
        grantsOnRequest: Bool = true
    ) {
        storedSettings = settings
        currentAuthorization = authorization
        self.grantsOnRequest = grantsOnRequest
    }

    public func settings() -> ReminderSettings {
        storedSettings
    }

    public func authorization() async -> ReminderAuthorization {
        currentAuthorization
    }

    public func requestAuthorization() async -> ReminderAuthorization {
        requestCount += 1
        if currentAuthorization == .notDetermined {
            currentAuthorization = grantsOnRequest ? .authorized : .denied
        }
        return currentAuthorization
    }

    public func updateSettings(_ settings: ReminderSettings) async {
        storedSettings = settings
        updates.append(settings)
    }
}
