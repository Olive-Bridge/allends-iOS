//
//  AppPreferencesTests.swift
//  AllEndsTests
//

@testable import AllEnds
import DiagnosticsTesting
import Domain
import DomainTesting
import Foundation
import Persistence
import PersistenceTesting
import Testing

@MainActor
@Suite("AppPreferences")
struct AppPreferencesTests {
    private let store = InMemoryKeyValueStore()
    private let reporter = SpyDiagnosticReporter()
    private let languageRepository = StubAppLanguageRepository(language: .korean)

    @Test("저장된 화면 모드가 없으면 시스템을 따른다")
    func init_noStoredAppearance_isSystem() {
        let preferences = makePreferences()

        #expect(preferences.appearance == .system)
    }

    @Test("화면 모드를 바꾸면 저장해 다음 실행에도 남는다")
    func setAppearance_persistsAcrossInstances() {
        makePreferences().setAppearance(.dark)

        #expect(makePreferences().appearance == .dark)
    }

    @Test("저장값을 해석할 수 없으면 보고하고 시스템을 따른다")
    func init_undecodableAppearance_reportsAndFallsBack() {
        store.set(Data("garbage".utf8), forKey: "appearanceMode")

        let preferences = makePreferences()

        #expect(preferences.appearance == .system)
        #expect(reporter.reported.count == 1)
    }

    @Test("저장된 글자 크기가 없으면 시스템을 따른다")
    func init_noStoredTextSize_isSystem() {
        let preferences = makePreferences()

        #expect(preferences.textSize == .system)
    }

    @Test("글자 크기를 바꾸면 저장해 다음 실행에도 남는다")
    func setTextSize_persistsAcrossInstances() {
        makePreferences().setTextSize(.large)

        #expect(makePreferences().textSize == .large)
    }

    @Test("저장된 글자 크기를 해석할 수 없으면 보고하고 시스템을 따른다")
    func init_undecodableTextSize_reportsAndFallsBack() {
        store.set(Data("garbage".utf8), forKey: "appTextSize")

        let preferences = makePreferences()

        #expect(preferences.textSize == .system)
        #expect(reporter.reported.count == 1)
    }

    @Test("같은 글자 크기를 다시 고르면 저장하지 않는다")
    func setTextSize_sameValue_doesNotStore() {
        let preferences = makePreferences()

        preferences.setTextSize(.system)

        #expect(store.data(forKey: "appTextSize") == nil)
    }

    @Test("언어를 바꾸면 저장소와 시스템 언어 목록에 쓴다")
    func setLanguage_writesRepositoryAndSystemLanguage() {
        var systemLanguages: [AppLanguage] = []
        let preferences = makePreferences(writeSystemLanguage: { systemLanguages.append($0) })

        preferences.setLanguage(.french)

        #expect(languageRepository.currentLanguage() == .french)
        #expect(systemLanguages == [.french])
    }

    @Test("언어를 바꾸면 갱신 진입점을 그 언어로 부른다")
    func setLanguage_callsLanguageChangeHook() {
        var changed: [AppLanguage] = []
        let preferences = makePreferences(onLanguageChange: { changed.append($0) })

        preferences.setLanguage(.english)

        #expect(changed == [.english])
    }

    @Test("처음 만들 때 저장된 언어로 화면 문구 언어를 정한다")
    func init_appliesStoredLanguage() {
        var applied: [AppLanguage] = []

        _ = makePreferences(applyLanguage: { applied.append($0) })

        #expect(applied == [.korean])
    }

    @Test("언어를 바꾸면 갱신 진입점보다 먼저 화면 문구 언어를 바꾼다")
    func setLanguage_appliesLanguageBeforeHook() {
        var calls: [String] = []
        let preferences = makePreferences(
            applyLanguage: { calls.append("apply:\($0.rawValue)") },
            onLanguageChange: { calls.append("hook:\($0.rawValue)") }
        )
        calls.removeAll()

        preferences.setLanguage(.french)

        #expect(calls == ["apply:fr", "hook:fr"])
    }

    @Test("같은 언어를 다시 고르면 아무것도 하지 않는다")
    func setLanguage_sameLanguage_doesNothing() {
        var changed: [AppLanguage] = []
        let preferences = makePreferences(onLanguageChange: { changed.append($0) })

        preferences.setLanguage(.korean)

        #expect(changed.isEmpty)
    }

    private func makePreferences(
        applyLanguage: @escaping (AppLanguage) -> Void = { _ in },
        writeSystemLanguage: @escaping (AppLanguage) -> Void = { _ in },
        onLanguageChange: @escaping (AppLanguage) -> Void = { _ in }
    ) -> AppPreferences {
        AppPreferences(
            store: store,
            languageRepository: languageRepository,
            reporter: reporter,
            applyLanguage: applyLanguage,
            writeSystemLanguage: writeSystemLanguage,
            onLanguageChange: onLanguageChange
        )
    }
}
