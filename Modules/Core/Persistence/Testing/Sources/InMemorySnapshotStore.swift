//
//  InMemorySnapshotStore.swift
//  PersistenceTesting
//

import Foundation
import Persistence

/// 메모리에만 값을 두는 `SnapshotStore`. 테스트에서 `FileSnapshotStore` 대신 쓴다.
public actor InMemorySnapshotStore: SnapshotStore {
    /// 지금 저장된 값. 테스트가 저장·삭제 결과를 확인할 때 읽는다.
    public private(set) var values: [String: Data]

    public init(values: [String: Data] = [:]) {
        self.values = values
    }

    public func data(for key: String) -> Data? {
        values[key]
    }

    public func set(_ data: Data, for key: String) {
        values[key] = data
    }

    public func remove(_ key: String) {
        values.removeValue(forKey: key)
    }

    @discardableResult
    public func remove(_ key: String, if shouldRemove: @Sendable (Data) -> Bool) -> Bool {
        guard let data = values[key], shouldRemove(data) else {
            return false
        }
        values.removeValue(forKey: key)
        return true
    }

    public func keys(withPrefix prefix: String) -> [String] {
        values.keys.filter { $0.hasPrefix(prefix) }
    }
}
