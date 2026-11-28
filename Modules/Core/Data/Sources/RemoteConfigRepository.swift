//
//  RemoteConfigRepository.swift
//  Data
//

import Diagnostics
import Domain
import Foundation
import Networking
import Persistence

/// 서버(`GET /v1/config?platform=ios&lang=…`)와 저장본으로 원격 설정을 주고, 닫은 공지를 기억하는 `ConfigRepository` 구현.
///
/// 보고 규칙은 `RemoteTodayRepository` 와 같다. 닫은 공지 id 는 키-값 저장소에, 마지막 설정은 스냅샷 `config` 에 둔다.
public struct RemoteConfigRepository: ConfigRepository {
    private let client: any APIProtocol
    private let settings: any KeyValueStore
    private let snapshots: SnapshotIO
    private let reporter: any DiagnosticReporting

    public init(
        client: any APIProtocol,
        settings: any KeyValueStore,
        store: any SnapshotStore,
        dateProvider: any CurrentDateProviding,
        reporter: any DiagnosticReporting
    ) {
        self.client = client
        self.settings = settings
        snapshots = SnapshotIO(store: store, dateProvider: dateProvider, reporter: reporter)
        self.reporter = reporter
    }

    public func cachedConfig() async -> AppConfig? {
        guard let snapshot = await snapshots.read(AppConfigSnapshot.self, key: SnapshotKey.config) else {
            return nil
        }
        guard let config = snapshot.payload.toDomain() else {
            snapshots.reportInvalidPayload()
            return nil
        }
        return config
    }

    public func refreshConfig(language: AppLanguage) async throws(ConfigError) -> AppConfig {
        let output: Operations.GetConfig.Output
        do {
            output = try await client.getConfig(query: .init(platform: .ios, lang: .init(language)))
        } catch {
            reporter.reportNetworkFailure(error)
            throw .unavailable
        }

        switch output {
        case let .ok(ok):
            let config: AppConfig
            do throws(ConfigError) {
                config = switch ok.body {
                case let .json(body):
                    try body.toDomain()
                }
            } catch {
                // 서버 로그에는 200 으로 남아 앱만 알 수 있으므로 보고한다.
                reporter.reportMappingFailure(operationID: OperationID.getConfig)
                throw error
            }
            if case let .json(body) = ok.body, config.notices.count < body.notices.count {
                // 주소를 해석하지 못한 공지를 뺐다. 나머지 설정은 그대로 쓴다.
                reporter.reportMappingFailure(operationID: OperationID.getConfig)
            }
            await snapshots.write(AppConfigSnapshot(config), key: SnapshotKey.config)
            return config
        case let .default(statusCode, response):
            if ServerErrorCode.isServerFailure(statusCode: statusCode) {
                throw .unavailable
            }
            reporter.reportUnexpectedServerResponse(
                operationID: OperationID.getConfig,
                statusCode: statusCode,
                serverCode: ServerErrorCode.rawCode(of: response)
            )
            throw .invalidData
        }
    }

    public func visibleNotices(in config: AppConfig, now: Date) -> [Notice] {
        let dismissed = dismissedIDs()
        return config.notices.filter { notice in
            notice.isActive(at: now) && !(notice.isDismissible && dismissed.contains(notice.id))
        }
    }

    public func dismissNotice(id: Int) {
        var ids = dismissedIDs()
        ids.insert(id)
        do {
            try settings.setValue(ids, for: SettingKeys.dismissedNoticeIDs)
        } catch {
            // Set<Int> 의 JSON 인코딩은 실제로 실패하지 않는다. 키 타입이 바뀌어도 빠뜨리지 않게 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }

    /// 닫은 공지 id. 읽지 못하면 보고하고 빈 집합(공지가 다시 보이는 쪽이 안전하다).
    private func dismissedIDs() -> Set<Int> {
        do {
            return try settings.value(for: SettingKeys.dismissedNoticeIDs)
        } catch {
            reporter.reportPersistenceFailure(error)
            return SettingKeys.dismissedNoticeIDs.defaultValue
        }
    }
}

private enum OperationID {
    static let getConfig = "getConfig"
}

private enum SettingKeys {
    static let dismissedNoticeIDs = SettingKey<Set<Int>>(name: "dismissedNoticeIDs", defaultValue: [])
}
