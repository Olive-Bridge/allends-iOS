//
//  ConfigRepository.swift
//  Domain
//

import Foundation

/// 원격 설정과 닫은 공지. 저장본과 서버를 나누는 규칙은 `TodayRepository` 와 같다.
///
/// 마지막으로 받은 설정을 저장해 두므로, 오프라인으로 실행해도 강제 업데이트가 유지된다.
public protocol ConfigRepository: Sendable {
    /// 기기에 저장된 마지막 설정. 없거나 읽지 못하면 `nil`.
    func cachedConfig() async -> AppConfig?
    /// 서버에서 받아 저장하고 돌려준다. 공지 문구는 `language` 로 받는다.
    func refreshConfig(language: AppLanguage) async throws(ConfigError) -> AppConfig
    /// 지금 보일 공지. 기간 밖이거나, 닫을 수 있는 공지 중 사용자가 닫은 것은 뺀다.
    func visibleNotices(in config: AppConfig, now: Date) -> [Notice]
    /// 공지를 닫았다고 기억한다. 닫을 수 없는 공지는 기억해도 계속 보인다.
    func dismissNotice(id: Int)
}
