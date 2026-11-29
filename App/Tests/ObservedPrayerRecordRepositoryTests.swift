//
//  ObservedPrayerRecordRepositoryTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Domain
import DomainTesting
import os
import Testing

@Suite("ObservedPrayerRecordRepository")
struct ObservedPrayerRecordRepositoryTests {
    private let base = InMemoryPrayerRecordRepository()
    private let recorded = OSAllocatedUnfairLock<[PrayerRecord]>(initialState: [])

    private func makeRepository() -> ObservedPrayerRecordRepository {
        ObservedPrayerRecordRepository(base: base) { [recorded] record in
            recorded.withLock { $0.append(record) }
        }
    }

    @Test("기도를 남기면 저장한 뒤 그 기록으로 알린다")
    func record_success_notifies() throws {
        let date = try #require(LocalDate(year: 2026, month: 11, day: 29))

        try makeRepository().record(iso2: "KR", on: date)

        #expect(base.records() == [PrayerRecord(iso2: "KR", date: date)])
        #expect(recorded.withLock { $0 } == [PrayerRecord(iso2: "KR", date: date)])
    }

    @Test("저장하지 못하면 알리지 않는다")
    func record_failure_doesNotNotify() throws {
        let date = try #require(LocalDate(year: 2026, month: 11, day: 29))
        base.setRecordError(.saveFailed)

        _ = try? makeRepository().record(iso2: "KR", on: date)

        #expect(recorded.withLock { $0 }.isEmpty)
    }
}
