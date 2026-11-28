//
//  LocalAppLanguageRepositoryTests.swift
//  DataTests
//

import Data
import DiagnosticsTesting
import Domain
import Foundation
import Persistence
import PersistenceTesting
import Testing

@Suite("LocalAppLanguageRepository")
struct LocalAppLanguageRepositoryTests {
    private let reporter = SpyDiagnosticReporter()

    @Test("고른 언어가 있으면 기기 언어보다 앞선다")
    func currentLanguage_selected_returnsSelected() {
        let repository = makeRepository(store: InMemoryKeyValueStore(), preferred: ["fr-FR"])

        repository.setLanguage(.korean)

        #expect(repository.currentLanguage() == .korean)
    }

    @Test("고른 언어가 없으면 기기 선호 언어로 정한다")
    func currentLanguage_noSelection_resolvesPreferred() {
        let repository = makeRepository(store: InMemoryKeyValueStore(), preferred: ["pt-BR"])

        #expect(repository.currentLanguage() == .portuguese)
    }

    @Test("저장값을 해석하지 못하면 기기 언어로 정한다")
    func currentLanguage_corrupted_resolvesPreferred() {
        let store = InMemoryKeyValueStore(values: [Self.storageKey: Data("not json".utf8)])
        let repository = makeRepository(store: store, preferred: ["es-ES"])

        #expect(repository.currentLanguage() == .spanish)
    }

    @Test("저장값을 해석하지 못하면 decodingFailed 를 보고한다")
    func currentLanguage_corrupted_reportsDecodingFailed() {
        let store = InMemoryKeyValueStore(values: [Self.storageKey: Data("not json".utf8)])
        let repository = makeRepository(store: store, preferred: ["es-ES"])

        _ = repository.currentLanguage()

        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("지원하지 않는 언어가 저장돼 있으면 보고하고 기기 언어로 정한다")
    func currentLanguage_unsupportedStored_reportsAndResolves() throws {
        let data = try JSONEncoder().encode("de")
        let store = InMemoryKeyValueStore(values: [Self.storageKey: data])
        let repository = makeRepository(store: store, preferred: ["ko-KR"])

        let language = repository.currentLanguage()

        #expect(language == .korean)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    private static let storageKey = "selectedLanguage"

    private func makeRepository(store: some KeyValueStore, preferred: [String]) -> LocalAppLanguageRepository {
        LocalAppLanguageRepository(store: store, preferredLanguages: { preferred }, reporter: reporter)
    }
}
