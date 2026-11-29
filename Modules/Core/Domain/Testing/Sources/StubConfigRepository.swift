//
//  StubConfigRepository.swift
//  DomainTesting
//

import Domain
import Foundation
import os

/// 정해 둔 설정을 돌려주는 `ConfigRepository`. 닫은 공지를 기억해 `visibleNotices` 에서 뺀다.
///
/// 동기 요구 사항(`visibleNotices`·`dismissNotice`)이 있어 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class StubConfigRepository: ConfigRepository {
    private struct Values {
        var cached: AppConfig?
        var refreshed: Result<AppConfig, ConfigError>
        var dismissedIDs: Set<Int> = []
        var refreshLanguages: [AppLanguage] = []
    }

    private let values: OSAllocatedUnfairLock<Values>

    public init(cached: AppConfig? = nil, refreshed: Result<AppConfig, ConfigError> = .failure(.unavailable)) {
        values = OSAllocatedUnfairLock(initialState: Values(cached: cached, refreshed: refreshed))
    }

    /// `refreshConfig` 로 요청한 언어. 순서대로 쌓인다.
    public var refreshLanguages: [AppLanguage] {
        values.withLock { $0.refreshLanguages }
    }

    /// 닫았다고 기억한 공지.
    public var dismissedIDs: Set<Int> {
        values.withLock { $0.dismissedIDs }
    }

    public func setCached(_ config: AppConfig?) {
        values.withLock { $0.cached = config }
    }

    public func cachedConfig() async -> AppConfig? {
        values.withLock { $0.cached }
    }

    public func refreshConfig(language: AppLanguage) async throws(ConfigError) -> AppConfig {
        let result = values.withLock { values in
            values.refreshLanguages.append(language)
            return values.refreshed
        }
        return try result.get()
    }

    public func visibleNotices(in config: AppConfig, now: Date) -> [Notice] {
        let dismissed = dismissedIDs
        return config.notices.filter { $0.isActive(at: now) && !($0.isDismissible && dismissed.contains($0.id)) }
    }

    public func dismissNotice(id: Int) {
        values.withLock { _ = $0.dismissedIDs.insert(id) }
    }
}
