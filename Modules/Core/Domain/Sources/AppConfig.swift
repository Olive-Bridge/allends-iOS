//
//  AppConfig.swift
//  Domain
//

/// 원격 설정(`GET /v1/config`): 업데이트 정책과 공지.
public struct AppConfig: Hashable, Sendable {
    /// 정책이 없으면 `nil`(업데이트 요구 없음).
    public let update: UpdatePolicy?
    /// 서버가 준 공지 전체. 보일 것만 고르려면 `ConfigRepository.visibleNotices(in:now:)`.
    public let notices: [Notice]

    public init(update: UpdatePolicy?, notices: [Notice]) {
        self.update = update
        self.notices = notices
    }
}
