//
//  StubWorldRepository.swift
//  DomainTesting
//

import Domain

/// 정해 둔 값을 돌려주는 `WorldRepository`. 정하지 않은 서버 요청은 `.unavailable` 로 실패한다.
public actor StubWorldRepository: WorldRepository {
    private var cached: WorldStats?
    private var refreshed: Result<WorldStats, WorldError>
    /// `refreshStats` 로 요청한 횟수.
    public private(set) var refreshCount = 0
    /// `refreshStats` 가 답하기 직전에 부른다. 서버를 기다리는 동안의 화면 상태를 확인할 때 쓴다.
    private var onRefresh: (@Sendable () async -> Void)?

    public init(cached: WorldStats? = nil, refreshed: Result<WorldStats, WorldError> = .failure(.unavailable)) {
        self.cached = cached
        self.refreshed = refreshed
    }

    public func setRefreshed(_ result: Result<WorldStats, WorldError>) {
        refreshed = result
    }

    public func setOnRefresh(_ hook: @escaping @Sendable () async -> Void) {
        onRefresh = hook
    }

    public func cachedStats() -> WorldStats? {
        cached
    }

    public func refreshStats() async throws(WorldError) -> WorldStats {
        refreshCount += 1
        await onRefresh?()
        return try refreshed.get()
    }
}
