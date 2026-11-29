//
//  LocalPrayerRecordRepositoryTests.swift
//  DataTests
//

import Data
import DiagnosticsTesting
import Domain
import Foundation
import PersistenceTesting
import Testing

@Suite("LocalPrayerRecordRepository")
struct LocalPrayerRecordRepositoryTests {
    private static let storageKey = "prayerRecords"
    private let reporter = SpyDiagnosticReporter()

    private func makeRepository(store: InMemoryKeyValueStore = InMemoryKeyValueStore()) -> LocalPrayerRecordRepository {
        LocalPrayerRecordRepository(store: store, reporter: reporter)
    }

    private static func corruptedStore() -> InMemoryKeyValueStore {
        InMemoryKeyValueStore(values: [storageKey: Data("not json".utf8)])
    }

    @Test("저장한 기록을 읽는다")
    func record_thenRecords_returnsRecord() throws {
        let repository = makeRepository()
        let today = try RepositoryTestSupport.today()

        try repository.record(iso2: "KR", on: today)

        #expect(repository.records() == [PrayerRecord(iso2: "KR", date: today)])
        #expect(repository.hasPrayed(iso2: "KR", on: today))
    }

    @Test("다른 날짜에는 기도하지 않은 것이다")
    func hasPrayed_otherDate_isFalse() throws {
        let repository = makeRepository()
        let today = try RepositoryTestSupport.today()

        try repository.record(iso2: "KR", on: today)

        #expect(!repository.hasPrayed(iso2: "KR", on: today.adding(days: 1)))
    }

    @Test("같은 나라·같은 날짜는 한 번만 저장한다")
    func record_duplicate_storedOnce() throws {
        let repository = makeRepository()
        let today = try RepositoryTestSupport.today()

        try repository.record(iso2: "KR", on: today)
        try repository.record(iso2: "KR", on: today)

        #expect(repository.records().count == 1)
    }

    @Test("다시 만든 저장소도 저장된 기록을 읽는다")
    func records_newInstance_readsStored() throws {
        let store = InMemoryKeyValueStore()
        let today = try RepositoryTestSupport.today()
        try makeRepository(store: store).record(iso2: "KR", on: today)

        #expect(makeRepository(store: store).records() == [PrayerRecord(iso2: "KR", date: today)])
    }

    @Test("저장값을 해석하지 못하면 빈 기록으로 읽고 보고한다")
    func records_corrupted_returnsEmptyAndReports() {
        let repository = makeRepository(store: Self.corruptedStore())

        #expect(repository.records().isEmpty)
        #expect(reporter.reported.map(\.errorType) == ["PersistenceError.decodingFailed"])
    }

    @Test("저장값을 해석하지 못하면 쓰기를 거절한다")
    func record_corrupted_throwsRecordsUnreadable() throws {
        let repository = makeRepository(store: Self.corruptedStore())
        let today = try RepositoryTestSupport.today()

        #expect(throws: PrayerRecordError.recordsUnreadable) {
            try repository.record(iso2: "KR", on: today)
        }
    }

    @Test("쓰기를 거절하면 저장값을 덮어쓰지 않는다")
    func record_corrupted_keepsStoredData() throws {
        let store = Self.corruptedStore()
        let repository = makeRepository(store: store)
        let today = try RepositoryTestSupport.today()

        _ = try? repository.record(iso2: "KR", on: today)

        #expect(store.data(forKey: Self.storageKey) == Data("not json".utf8))
    }

    @Test("한 번 읽은 기록은 다시 해석하지 않는다")
    func records_afterFirstRead_usesKeptRecords() throws {
        let store = InMemoryKeyValueStore()
        let repository = makeRepository(store: store)
        let today = try RepositoryTestSupport.today()
        try repository.record(iso2: "KR", on: today)

        store.set(Data("not json".utf8), forKey: Self.storageKey)

        #expect(repository.records() == [PrayerRecord(iso2: "KR", date: today)])
        #expect(reporter.reported.isEmpty)
    }

    @Test("해석하지 못한 값은 두지 않고 다음 읽기에서 다시 본다")
    func records_afterCorruptedRead_readsAgain() throws {
        let store = Self.corruptedStore()
        let repository = makeRepository(store: store)
        _ = repository.records()

        store.removeValue(forKey: Self.storageKey)
        try repository.record(iso2: "KR", on: RepositoryTestSupport.today())

        #expect(repository.records().count == 1)
    }
}
