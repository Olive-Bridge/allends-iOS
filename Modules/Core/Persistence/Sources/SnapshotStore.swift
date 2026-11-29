//
//  SnapshotStore.swift
//  Persistence
//

import Foundation

/// 서버 응답 하나를 통째로 저장하는 저장소. 키 하나가 스냅샷 하나다.
///
/// 질의가 필요 없는 "통째로 쓰고 통째로 지우는" 데이터용이다. 형식(JSON 등)과 저장 날짜는 쓰는 쪽(Data)이 정해
/// `Data` 안에 담는다. 파일 수정 시각은 Required Reason API 라 쓰지 않는다.
///
/// 앱은 `FileSnapshotStore` 를, 테스트는 `PersistenceTesting` 의 `InMemorySnapshotStore` 를 쓴다.
/// 키는 `[A-Za-z0-9_-]` 만 쓴다. 키 이름은 쓰는 쪽(Data)이 만든다.
public protocol SnapshotStore: Sendable {
    /// 저장된 값. 없으면 `nil`.
    func data(for key: String) async throws(PersistenceError) -> Data?
    /// 값을 저장한다. 같은 키의 값은 바꾼다.
    func set(_ data: Data, for key: String) async throws(PersistenceError)
    /// 저장된 값을 지운다. 값이 없어도 성공한다.
    func remove(_ key: String) async throws(PersistenceError)
    /// 저장된 값이 `shouldRemove` 를 만족할 때만 지운다. 값이 없으면 아무것도 하지 않는다.
    ///
    /// 읽기·판정·지우기를 저장소 격리 안에서 한 번에 한다. 읽고 나서 지우는 사이에 들어온 새 저장을 지우지 않기 위해서다.
    /// - Returns: 지웠으면 `true`.
    @discardableResult
    func remove(_ key: String, if shouldRemove: @Sendable (Data) -> Bool) async throws(PersistenceError) -> Bool
    /// `prefix` 로 시작하는 저장된 키. 순서는 정하지 않는다.
    func keys(withPrefix prefix: String) async throws(PersistenceError) -> [String]
}
