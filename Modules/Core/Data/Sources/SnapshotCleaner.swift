//
//  SnapshotCleaner.swift
//  Data
//

import Diagnostics
import Domain
import Foundation
import Persistence

/// 오래된 저장본을 지운다.
///
/// - `today_<날짜>`: 날짜가 어제보다 이전이면 지운다.
/// - `country_…`(나라 상세), `world`: Joshua Project 수치가 담겨 있어(약관: 기기에 며칠 치만) `savedOn` 이 어제보다 이전이면 지운다.
/// - 해석할 수 없는 저장본(형식이 바뀐 옛 저장본 등)도 지운다. 읽기 자체가 실패하면 일시적일 수 있어 두고 다음 정리 때 다시 본다.
/// - 나라 목록과 설정은 수치가 없어 두고, 서버에서 새로 받을 때 바뀐다.
///
/// 실패는 보고하고 다음 키로 넘어간다.
struct SnapshotCleaner: Sendable {
    private let store: any SnapshotStore
    private let reporter: any DiagnosticReporting

    init(store: any SnapshotStore, reporter: any DiagnosticReporting) {
        self.store = store
        self.reporter = reporter
    }

    func clean(today: LocalDate) async {
        let yesterday = today.adding(days: -1)
        for key in await keys(withPrefix: SnapshotKey.todayPrefix) {
            let date = SnapshotKey.todayDate(from: key)
            if date.map({ $0 < yesterday }) ?? true {
                await remove(key)
            }
        }
        let jpKeys = await keys(withPrefix: SnapshotKey.countryDetailPrefix) + keys(withPrefix: SnapshotKey.world)
        for key in jpKeys where key == SnapshotKey.world || key.hasPrefix(SnapshotKey.countryDetailPrefix) {
            switch await savedOn(key) {
            case let .date(savedOn) where savedOn < yesterday:
                await remove(key)
            case .unreadable:
                await remove(key)
            case .date, .missing, .readFailed:
                // 읽기 실패는 일시적일 수 있어 지우지 않고 다음 정리 때 다시 본다(보고는 savedOn 이 했다).
                continue
            }
        }
    }

    private func keys(withPrefix prefix: String) async -> [String] {
        do {
            return try await store.keys(withPrefix: prefix)
        } catch {
            reporter.reportPersistenceFailure(error)
            return []
        }
    }

    /// 저장 날짜. 읽기 실패는 보고하고 `.readFailed`, 형식을 해석하지 못하면 `.unreadable`(지울 대상이라 보고하지 않는다).
    private func savedOn(_ key: String) async -> SavedOn {
        let data: Data?
        do {
            data = try await store.data(for: key)
        } catch {
            reporter.reportPersistenceFailure(error)
            return .readFailed
        }
        guard let data else {
            return .missing
        }
        // 봉투의 savedOn 만 읽는다. payload 형식이 바뀌어도 날짜로 정리할 수 있다.
        guard let envelope = try? JSONDecoder().decode(SavedOnEnvelope.self, from: data) else {
            return .unreadable
        }
        return .date(envelope.savedOn)
    }

    private func remove(_ key: String) async {
        do {
            try await store.remove(key)
        } catch {
            reporter.reportPersistenceFailure(error)
        }
    }
}

/// 저장본의 저장 날짜를 읽은 결과.
private enum SavedOn {
    case date(LocalDate)
    /// 키 목록을 읽은 뒤 지워졌다.
    case missing
    /// 형식을 해석할 수 없다(옛 저장 형식 등).
    case unreadable
    /// 저장소가 읽기에 실패했다.
    case readFailed
}

/// `Snapshot` 봉투에서 저장 날짜만 읽는다.
private struct SavedOnEnvelope: Decodable {
    let savedOn: LocalDate
}
