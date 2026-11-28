//
//  WorldRepository.swift
//  Domain
//

/// 세계 현황. 저장본과 서버를 나누는 규칙은 `TodayRepository` 와 같다.
public protocol WorldRepository: Sendable {
    /// 기기에 저장된 세계 현황. 없거나 읽지 못하면 `nil`.
    func cachedStats() async -> WorldStats?
    /// 서버에서 받아 저장하고 돌려준다.
    func refreshStats() async throws(WorldError) -> WorldStats
}
