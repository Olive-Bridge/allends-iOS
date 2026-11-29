//
//  LocalPinnedCountryRepositoryTests.swift
//  DataTests
//

import Data
import DiagnosticsTesting
import Domain
import Foundation
import PersistenceTesting
import Testing

@Suite("LocalPinnedCountryRepository")
struct LocalPinnedCountryRepositoryTests {
    private static let storageKey = "pinnedCountries"
    private let reporter = SpyDiagnosticReporter()

    private func makeRepository(store: InMemoryKeyValueStore = InMemoryKeyValueStore()) -> LocalPinnedCountryRepository {
        LocalPinnedCountryRepository(store: store, reporter: reporter)
    }

    @Test("저장한 적이 없으면 빈 목록이다")
    func pinnedISO2s_initial_isEmpty() {
        #expect(makeRepository().pinnedISO2s().isEmpty)
    }

    @Test("저장한 순서를 그대로 읽는다")
    func setPinned_keepsOrder() {
        let repository = makeRepository()

        repository.setPinned(["MM", "KR", "JP"])

        #expect(repository.pinnedISO2s() == ["MM", "KR", "JP"])
    }

    @Test("중복은 처음 것만 남긴다")
    func setPinned_duplicates_keepsFirst() {
        let repository = makeRepository()

        repository.setPinned(["KR", "JP", "KR"])

        #expect(repository.pinnedISO2s() == ["KR", "JP"])
    }

    @Test("다시 만든 저장소도 저장된 목록을 읽는다")
    func pinnedISO2s_newInstance_readsStored() {
        let store = InMemoryKeyValueStore()
        makeRepository(store: store).setPinned(["KR"])

        #expect(makeRepository(store: store).pinnedISO2s() == ["KR"])
    }

    @Test("저장값을 해석하지 못하면 빈 목록으로 읽고 보고한다")
    func pinnedISO2s_corrupted_returnsEmptyAndReports() {
        let store = InMemoryKeyValueStore(values: [Self.storageKey: Data("not json".utf8)])
        let repository = makeRepository(store: store)

        #expect(repository.pinnedISO2s().isEmpty)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }
}
