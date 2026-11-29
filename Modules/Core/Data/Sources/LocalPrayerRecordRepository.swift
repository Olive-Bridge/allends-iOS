//
//  LocalPrayerRecordRepository.swift
//  Data
//

import Diagnostics
import Domain
import os
import Persistence

/// 기기 안 키-값 저장소(UserDefaults)에 기도 기록을 두는 `PrayerRecordRepository` 구현.
///
/// 보고 규칙: 저장값을 해석하지 못하면 `reportPersistenceFailure(_:)` 로 보고하고 빈 기록으로 읽는다.
/// 이때 쓰면 저장된 기록을 덮어 지우므로 `record(iso2:on:)` 는 `.recordsUnreadable` 로 거절한다.
///
/// 읽고-더하고-쓰는 세 단계가 겹치지 않도록 락으로 감싼다. 프로토콜이 동기라 actor 를 쓸 수 없다.
///
/// 화면의 ViewModel 이 생성자에서 동기로 읽으므로, 한 번 해석한 기록은 락 안에 두고 다시 해석하지 않는다.
/// 이 키는 이 저장소만 쓰므로 쓸 때 함께 바꾸면 저장값과 어긋나지 않는다. 해석하지 못한 값은 두지 않는다(다음 읽기에서 다시 본다).
public final class LocalPrayerRecordRepository: PrayerRecordRepository {
    private let store: any KeyValueStore
    private let reporter: any DiagnosticReporting
    /// 마지막으로 읽거나 쓴 기록. 아직 읽지 않았으면 `nil`.
    private let cache = OSAllocatedUnfairLock<[PrayerRecordSnapshot]?>(initialState: nil)

    public init(store: any KeyValueStore, reporter: any DiagnosticReporting) {
        self.store = store
        self.reporter = reporter
    }

    public func records() -> [PrayerRecord] {
        cache.withLock { cached in
            // 해석 실패는 readSnapshots 가 보고했다. 빈 기록으로 읽는다(타입 문서의 보고 규칙).
            (try? readSnapshots(cached: &cached)) ?? []
        }.map { $0.toDomain() }
    }

    public func hasPrayed(iso2: String, on date: LocalDate) -> Bool {
        records().contains(PrayerRecord(iso2: iso2, date: date))
    }

    public func record(iso2: String, on date: LocalDate) throws(PrayerRecordError) {
        let snapshot = PrayerRecordSnapshot(PrayerRecord(iso2: iso2, date: date))
        let result = cache.withLock { cached in append(snapshot, cached: &cached) }
        try result.get()
    }

    /// 저장된 기록에 `snapshot` 을 더한다. 이미 있으면 그대로 둔다. 락 안에서만 부른다.
    private func append(
        _ snapshot: PrayerRecordSnapshot,
        cached: inout [PrayerRecordSnapshot]?
    ) -> Result<Void, PrayerRecordError> {
        let snapshots: [PrayerRecordSnapshot]
        do {
            snapshots = try readSnapshots(cached: &cached)
        } catch {
            return .failure(.recordsUnreadable)
        }
        guard !snapshots.contains(snapshot) else {
            return .success(())
        }
        do {
            try store.setValue(snapshots + [snapshot], for: SettingKeys.prayerRecords)
        } catch {
            reporter.reportPersistenceFailure(error)
            return .failure(.saveFailed)
        }
        cached = snapshots + [snapshot]
        return .success(())
    }

    /// 저장된 기록. 앞서 읽었으면 그 값을 쓰고, 처음이면 해석해 `cached` 에 둔다.
    /// 해석하지 못하면 보고하고 던진다. 락 안에서만 부른다.
    private func readSnapshots(cached: inout [PrayerRecordSnapshot]?) throws(PersistenceError) -> [PrayerRecordSnapshot] {
        if let cached {
            return cached
        }
        do {
            let snapshots = try store.value(for: SettingKeys.prayerRecords)
            cached = snapshots
            return snapshots
        } catch {
            reporter.reportPersistenceFailure(error)
            throw error
        }
    }
}

private enum SettingKeys {
    static let prayerRecords = SettingKey<[PrayerRecordSnapshot]>(name: "prayerRecords", defaultValue: [])
}
