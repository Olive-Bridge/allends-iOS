//
//  InMemoryPrayerRecordRepository.swift
//  DomainTesting
//

import Domain
import os

/// 메모리에 기록을 두는 `PrayerRecordRepository`. `setRecordError(_:)` 로 저장 실패를 만든다.
///
/// 프로토콜이 동기라 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class InMemoryPrayerRecordRepository: PrayerRecordRepository {
    private struct State {
        var records: [PrayerRecord]
        var recordError: PrayerRecordError?
        var recordCallCount = 0
    }

    private let state: OSAllocatedUnfairLock<State>

    public init(records: [PrayerRecord] = []) {
        state = OSAllocatedUnfairLock(initialState: State(records: records))
    }

    /// `record(iso2:on:)` 를 부른 횟수(실패·중복 포함).
    public var recordCallCount: Int {
        state.withLock { $0.recordCallCount }
    }

    /// 이후 `record(iso2:on:)` 가 이 에러를 낸다. `nil` 이면 다시 저장한다.
    public func setRecordError(_ error: PrayerRecordError?) {
        state.withLock { $0.recordError = error }
    }

    public func records() -> [PrayerRecord] {
        state.withLock { $0.records }
    }

    public func hasPrayed(iso2: String, on date: LocalDate) -> Bool {
        state.withLock { $0.records.contains(PrayerRecord(iso2: iso2, date: date)) }
    }

    public func record(iso2: String, on date: LocalDate) throws(PrayerRecordError) {
        let error: PrayerRecordError? = state.withLock { state in
            state.recordCallCount += 1
            if let error = state.recordError {
                return error
            }
            let record = PrayerRecord(iso2: iso2, date: date)
            if !state.records.contains(record) {
                state.records.append(record)
            }
            return nil
        }
        if let error {
            throw error
        }
    }
}
