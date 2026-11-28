//
//  SnapshotIO.swift
//  Data
//

import Diagnostics
import Domain
import Foundation
import Persistence

/// 저장본을 JSON 봉투(`Snapshot`)로 읽고 쓴다. 실패는 보고하고 삼킨다.
///
/// 저장본은 서버 결과의 보조물이라, 읽기 실패는 "없음"으로, 쓰기 실패는 "저장 안 됨"으로 다룬다.
/// 화면은 저장 실패를 구분하지 않는다.
struct SnapshotIO: Sendable {
    private let store: any SnapshotStore
    private let dateProvider: any CurrentDateProviding
    private let reporter: any DiagnosticReporting

    init(store: any SnapshotStore, dateProvider: any CurrentDateProviding, reporter: any DiagnosticReporting) {
        self.store = store
        self.dateProvider = dateProvider
        self.reporter = reporter
    }

    /// 저장본. 없으면 `nil`, 읽지 못하거나 해석하지 못하면 보고하고 `nil`.
    func read<Payload: Codable & Sendable>(_: Payload.Type, key: String) async -> Snapshot<Payload>? {
        let data: Data?
        do {
            data = try await store.data(for: key)
        } catch {
            reporter.reportPersistenceFailure(error)
            return nil
        }
        guard let data else {
            return nil
        }
        do {
            return try JSONDecoder().decode(Snapshot<Payload>.self, from: data)
        } catch {
            // 원인 에러에는 저장 내용이 들어갈 수 있어 case 만 보고한다.
            reporter.reportPersistenceFailure(.decodingFailed)
            return nil
        }
    }

    /// 오늘 날짜를 붙여 저장한다. 실패하면 보고만 한다.
    func write(_ payload: some Codable & Sendable, key: String) async {
        let data: Data
        do {
            data = try JSONEncoder().encode(Snapshot(savedOn: dateProvider.today(), payload: payload))
        } catch {
            // 원인 에러는 PersistenceError 의 Equatable 을 위해 담지 않는다.
            reporter.reportPersistenceFailure(.encodingFailed)
            return
        }
        do {
            try await store.set(data, for: key)
        } catch {
            reporter.reportPersistenceFailure(error)
        }
    }

    /// 저장본 DTO 를 도메인으로 바꾸지 못했을 때(앱이 모르는 값) 보고한다.
    func reportInvalidPayload() {
        reporter.reportPersistenceFailure(.decodingFailed)
    }
}
