//
//  AppGateViewModel.swift
//  AllEnds
//

import Data
import Diagnostics
import Domain
import Foundation
import Observation
import Persistence

/// 앱 전체를 덮는 화면(`AppGate`)을 정한다.
///
/// 시작할 때 저장된 마지막 설정으로 먼저 판정해 오프라인에서도 강제 업데이트가 유지된다.
/// 활성화 때 받은 설정은 `AppActivationRefresher` 가 `update(config:)` 로 넘긴다.
/// 다시 활성화될 때와 자정에는 `reevaluate()` 로 지금 시각에 맞춰 다시 고른다.
/// 앱을 쓰는 중에 공지가 시작하거나 끝나는 시각이 오면 그때도 다시 고른다(점검 공지가 끝나면 바로 풀린다).
@MainActor
@Observable
final class AppGateViewModel {
    private(set) var gate: AppGate = .none

    @ObservationIgnored private var config: AppConfig?
    /// 서버에서 받은 설정을 넘겨받았는지. 늦게 끝난 저장본 읽기가 새 설정을 덮지 않게 한다.
    @ObservationIgnored private var hasReceivedConfig = false
    @ObservationIgnored private let configRepository: any ConfigRepository
    @ObservationIgnored private let store: any KeyValueStore
    @ObservationIgnored private let reporter: any DiagnosticReporting
    @ObservationIgnored private let appVersion: AppVersion?
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let wait: (Duration) async throws -> Void
    /// 다음 공지 경계(시작·끝)에서 다시 판정할 작업. 판정할 때마다 바꾼다.
    /// **테스트 전용**으로 읽는다: 경계 판정이 끝나기를 기다릴 때만 쓴다.
    @ObservationIgnored private(set) var boundaryTask: Task<Void, Never>?

    /// - Parameters:
    ///   - appVersion: 설치된 앱 버전. 해석하지 못했으면 `nil` 이고 업데이트를 요구하지 않는다.
    ///   - now: 공지 기간을 판정할 지금 시각.
    ///   - wait: 다음 공지 경계까지 기다린다. 취소되면 던진다.
    init(
        configRepository: any ConfigRepository,
        store: any KeyValueStore,
        reporter: any DiagnosticReporting,
        appVersion: AppVersion?,
        now: @escaping () -> Date = Date.init,
        wait: @escaping (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) {
        self.configRepository = configRepository
        self.store = store
        self.reporter = reporter
        self.appVersion = appVersion
        self.now = now
        self.wait = wait
    }

    /// 저장된 마지막 설정으로 판정한다. 앱 루트가 처음 나타날 때 부른다.
    func start() async {
        let cached = await configRepository.cachedConfig()
        guard !hasReceivedConfig else { return }
        config = cached
        evaluate()
    }

    /// 서버에서 새로 받은 설정으로 판정한다.
    func update(config: AppConfig) {
        hasReceivedConfig = true
        self.config = config
        evaluate()
    }

    /// 가진 설정을 지금 시각으로 다시 판정한다.
    func reevaluate() {
        evaluate()
    }

    /// 지금 화면을 닫는다. 강제 업데이트와 닫을 수 없는 공지는 닫히지 않는다.
    func dismiss() {
        switch gate {
        case let .recommendedUpdate(policy):
            rememberDismissedUpdate(policy.latestVersion)
        case let .notice(notice):
            configRepository.dismissNotice(id: notice.id)
        case .none, .requiredUpdate, .blockingNotice:
            return
        }
        evaluate()
    }

    private func evaluate() {
        boundaryTask?.cancel()
        boundaryTask = nil
        guard let config else {
            gate = .none
            return
        }
        let current = now()
        let visible = configRepository.visibleNotices(in: config, now: current)
        gate = AppGate.resolve(
            update: config.update,
            notices: visible,
            appVersion: appVersion,
            dismissedUpdateVersion: dismissedUpdateVersion()
        )
        scheduleNextBoundary(visible: visible, all: config.notices, after: current)
    }

    /// 지금 보이는 공지가 끝나는 시각과 아직 시작하지 않은 공지가 시작하는 시각 중 가장 이른 때에 다시 판정한다.
    ///
    /// 닫은 공지는 `visibleNotices` 가 이미 뺐으므로 그 끝 시각에는 깨지 않는다. 닫은 규칙은 저장소만 안다.
    private func scheduleNextBoundary(visible: [Notice], all: [Notice], after current: Date) {
        let ends = visible.compactMap(\.endsAt).filter { $0 > current }
        let starts = all.map(\.startsAt).filter { $0 > current }
        guard let next = (ends + starts).min() else { return }
        let wait = wait
        boundaryTask = Task { [weak self] in
            do {
                try await wait(.seconds(next.timeIntervalSince(current)))
            } catch {
                // 다시 판정하며 취소했다. 새 작업이 이어받는다.
                return
            }
            // 기다림이 끝난 뒤 메인 액터로 돌아오기 전에 취소될 수 있다.
            guard !Task.isCancelled else { return }
            self?.evaluate()
        }
    }

    private func dismissedUpdateVersion() -> AppVersion? {
        do {
            return try store.value(for: SettingKeys.dismissedUpdateVersion).flatMap(AppVersion.init(string:))
        } catch {
            // 읽지 못하면 닫은 적이 없는 것으로 본다. 권장 업데이트가 한 번 더 뜰 뿐이다.
            reporter.reportPersistenceFailure(error)
            return nil
        }
    }

    private func rememberDismissedUpdate(_ version: AppVersion) {
        do {
            try store.setValue(version.description, for: SettingKeys.dismissedUpdateVersion)
        } catch {
            // 문자열 인코딩이라 실제로는 실패하지 않는다. 실패하면 권장 업데이트가 다시 떠 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }
}

private enum SettingKeys {
    /// 권장 업데이트를 닫았을 때의 최신 버전(`1.2.0`). 더 새 버전이 나오면 다시 뜬다.
    static let dismissedUpdateVersion = SettingKey<String?>(name: "dismissedUpdateVersion", defaultValue: nil)
}
