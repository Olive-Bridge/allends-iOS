//
//  RemoteWorldRepository.swift
//  Data
//

import Diagnostics
import Domain
import Networking
import Persistence

/// 서버(`GET /v1/world`)와 저장본으로 세계 현황을 주는 `WorldRepository` 구현.
///
/// 보고 규칙은 `RemoteTodayRepository` 와 같다.
public struct RemoteWorldRepository: WorldRepository {
    private let client: any APIProtocol
    private let snapshots: SnapshotIO
    private let reporter: any DiagnosticReporting

    public init(
        client: any APIProtocol,
        store: any SnapshotStore,
        dateProvider: any CurrentDateProviding,
        reporter: any DiagnosticReporting
    ) {
        self.client = client
        snapshots = SnapshotIO(store: store, dateProvider: dateProvider, reporter: reporter)
        self.reporter = reporter
    }

    public func cachedStats() async -> WorldStats? {
        guard let snapshot = await snapshots.read(WorldStatsSnapshot.self, key: SnapshotKey.world) else {
            return nil
        }
        guard let stats = snapshot.payload.toDomain() else {
            snapshots.reportInvalidPayload()
            return nil
        }
        return stats
    }

    public func refreshStats() async throws(WorldError) -> WorldStats {
        let output: Operations.GetWorld.Output
        do {
            output = try await client.getWorld()
        } catch {
            reporter.reportNetworkFailure(error)
            throw .unavailable
        }

        switch output {
        case let .ok(ok):
            let stats: WorldStats
            do throws(WorldError) {
                stats = switch ok.body {
                case let .json(body):
                    try body.toDomain()
                }
            } catch {
                // 서버 로그에는 200 으로 남아 앱만 알 수 있으므로 보고한다.
                reporter.reportMappingFailure(operationID: OperationID.getWorld)
                throw error
            }
            await snapshots.write(WorldStatsSnapshot(stats), key: SnapshotKey.world)
            return stats
        case let .default(statusCode, response):
            if ServerErrorCode.isServerFailure(statusCode: statusCode) {
                throw .unavailable
            }
            reporter.reportUnexpectedServerResponse(
                operationID: OperationID.getWorld,
                statusCode: statusCode,
                serverCode: ServerErrorCode.rawCode(of: response)
            )
            throw .invalidData
        }
    }
}

private enum OperationID {
    static let getWorld = "getWorld"
}
