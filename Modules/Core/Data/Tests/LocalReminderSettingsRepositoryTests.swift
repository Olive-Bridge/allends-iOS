//
//  LocalReminderSettingsRepositoryTests.swift
//  DataTests
//

import Data
import DiagnosticsTesting
import Domain
import Foundation
import PersistenceTesting
import Testing

@Suite("LocalReminderSettingsRepository")
struct LocalReminderSettingsRepositoryTests {
    private static let storageKey = "reminderSettings"
    private let reporter = SpyDiagnosticReporter()

    private func makeRepository(
        store: InMemoryKeyValueStore = InMemoryKeyValueStore()
    ) -> LocalReminderSettingsRepository {
        LocalReminderSettingsRepository(store: store, reporter: reporter)
    }

    @Test("저장한 적이 없으면 기본값(켜짐, 시각 3개)이다")
    func settings_initial_isDefault() {
        #expect(makeRepository().settings() == .default)
    }

    @Test("저장한 설정을 다시 만든 저장소도 읽는다")
    func setSettings_newInstance_readsStored() throws {
        let store = InMemoryKeyValueStore()
        let time = try #require(ReminderTime(hour: 9, minute: 15))
        let settings = ReminderSettings(isEnabled: false, times: [time])

        makeRepository(store: store).setSettings(settings)

        #expect(makeRepository(store: store).settings() == settings)
    }

    @Test("저장값을 해석하지 못하면 기본값으로 읽고 보고한다")
    func settings_corrupted_returnsDefaultAndReports() {
        let store = InMemoryKeyValueStore(values: [Self.storageKey: Data("not json".utf8)])

        #expect(makeRepository(store: store).settings() == .default)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("범위 밖의 시각이 저장돼 있으면 해석하지 못한 것으로 본다")
    func settings_outOfRangeTime_returnsDefault() {
        let json = #"{"isEnabled":true,"times":[{"hour":25,"minute":0}]}"#
        let store = InMemoryKeyValueStore(values: [Self.storageKey: Data(json.utf8)])

        #expect(makeRepository(store: store).settings() == .default)
    }
}
