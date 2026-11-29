//
//  FailingSnapshotStore.swift
//  PersistenceTesting
//

import Foundation
import Persistence

/// 모든 호출에서 같은 에러를 던지는 `SnapshotStore`. 저장 실패 경로를 테스트할 때 쓴다.
public struct FailingSnapshotStore: SnapshotStore {
    private let error: PersistenceError

    public init(error: PersistenceError = .operationFailed) {
        self.error = error
    }

    public func data(for _: String) throws(PersistenceError) -> Data? {
        throw error
    }

    public func set(_: Data, for _: String) throws(PersistenceError) {
        throw error
    }

    public func remove(_: String) throws(PersistenceError) {
        throw error
    }

    public func remove(_: String, if _: @Sendable (Data) -> Bool) throws(PersistenceError) -> Bool {
        throw error
    }

    public func keys(withPrefix _: String) throws(PersistenceError) -> [String] {
        throw error
    }
}
