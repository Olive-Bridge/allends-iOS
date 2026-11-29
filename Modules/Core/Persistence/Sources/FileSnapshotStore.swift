//
//  FileSnapshotStore.swift
//  Persistence
//

import Foundation

/// 키마다 파일 하나(`<키>.json`)에 저장하는 `SnapshotStore`.
///
/// 폴더는 App 이 정한다(`Application Support` 아래 하위 폴더). 시스템이 비울 수 있는 `Caches` 에는 두지 않는다.
/// 첫 사용 때 폴더를 만들고 백업에서 뺀다(`isExcludedFromBackup`). 서버에서 다시 받을 수 있는 데이터다.
///
/// 디스크에 그대로 넘기는 얇은 어댑터라 단위 테스트하지 않는다(테스트 규약: 디스크에 의존하지 않는다).
public actor FileSnapshotStore: SnapshotStore {
    private let directory: URL
    private var isPrepared = false

    public init(directory: URL) {
        self.directory = directory
    }

    public func data(for key: String) throws(PersistenceError) -> Data? {
        try prepare()
        do {
            return try Data(contentsOf: fileURL(for: key))
        } catch CocoaError.fileReadNoSuchFile {
            return nil
        } catch {
            // 원인은 PersistenceError 의 Equatable 을 위해 담지 않는다. 보고는 부르는 쪽이 한다.
            throw .operationFailed
        }
    }

    public func set(_ data: Data, for key: String) throws(PersistenceError) {
        try prepare()
        do {
            try data.write(to: fileURL(for: key), options: .atomic)
        } catch {
            // 원인은 PersistenceError 의 Equatable 을 위해 담지 않는다. 보고는 부르는 쪽이 한다.
            throw .operationFailed
        }
    }

    public func remove(_ key: String) throws(PersistenceError) {
        try prepare()
        do {
            try FileManager.default.removeItem(at: fileURL(for: key))
        } catch CocoaError.fileNoSuchFile {
            // 없는 값을 지우는 것은 성공이다(프로토콜 계약).
            return
        } catch {
            // 원인은 PersistenceError 의 Equatable 을 위해 담지 않는다. 보고는 부르는 쪽이 한다.
            throw .operationFailed
        }
    }

    @discardableResult
    public func remove(_ key: String, if shouldRemove: @Sendable (Data) -> Bool) throws(PersistenceError) -> Bool {
        // actor 안에서 읽기와 지우기를 잇는다. 사이에 다른 호출이 끼어들지 않는다.
        guard let data = try data(for: key), shouldRemove(data) else {
            return false
        }
        try remove(key)
        return true
    }

    public func keys(withPrefix prefix: String) throws(PersistenceError) -> [String] {
        try prepare()
        let names: [String]
        do {
            names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        } catch {
            // 원인은 PersistenceError 의 Equatable 을 위해 담지 않는다. 보고는 부르는 쪽이 한다.
            throw .operationFailed
        }
        let suffix = FileName.suffix
        return names
            .filter { $0.hasSuffix(suffix) }
            .map { String($0.dropLast(suffix.count)) }
            .filter { $0.hasPrefix(prefix) }
    }

    /// 폴더를 만들고 백업에서 뺀다. 성공하면 다시 하지 않는다.
    private func prepare() throws(PersistenceError) {
        guard !isPrepared else { return }
        var url = directory
        do {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try url.setResourceValues(values)
        } catch {
            // 원인은 PersistenceError 의 Equatable 을 위해 담지 않는다. 보고는 부르는 쪽이 한다.
            throw .storeUnavailable
        }
        isPrepared = true
    }

    private func fileURL(for key: String) -> URL {
        guard Self.isValid(key) else {
            preconditionFailure("스냅샷 키(\(key))에 [A-Za-z0-9_-] 밖의 문자가 있다. 키는 Data 가 만든다.")
        }
        return directory.appendingPathComponent(key + FileName.suffix, isDirectory: false)
    }

    private static func isValid(_ key: String) -> Bool {
        !key.isEmpty && key.unicodeScalars.allSatisfy { FileName.allowed.contains($0) }
    }
}

private enum FileName {
    static let suffix = ".json"
    static let allowed: CharacterSet = {
        var set = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        set.insert(charactersIn: "_-")
        return set
    }()
}
