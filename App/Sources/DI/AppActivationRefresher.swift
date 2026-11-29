//
//  AppActivationRefresher.swift
//  AllEnds
//

import Domain
import SwiftUI

/// 앱이 활성화될 때 설정 받기와 하루치 준비를 뒤에서 실행한다. 결과는 기다리지 않는다.
/// 받은 설정은 `deliverConfig` 로 넘긴다(앱 전체를 덮는 화면이 판정한다).
///
/// 첫 실행과 백그라운드에서 돌아올 때만 실행한다. 알림 센터·권한 알림·Face ID 처럼 `.inactive` 를 잠깐 거쳐
/// 다시 `.active` 가 되는 경우는 건너뛴다(그때마다 스냅샷 쓰기와 정리가 다시 돌지 않게).
/// 실패는 각 Repository 가 보고하고 삼킨다. 화면은 저장본(`cached…`)으로 읽는다.
@MainActor
final class AppActivationRefresher {
    private let configRepository: any ConfigRepository
    private let preparer: any DailyContentPreparing
    private let languageRepository: any AppLanguageRepository
    /// `false` 면 아무것도 하지 않는다. 앱 테스트가 앱을 호스트로 띄울 때 실제 서버를 부르지 않게 한다.
    private let isEnabled: Bool
    private let deliverConfig: @MainActor (AppConfig) -> Void
    /// 마지막으로 시작한 실행의 번호.
    private var generation = 0
    /// 마지막으로 설정을 넘긴 실행의 번호. 늦게 끝난 앞선 실행(이전 언어)의 설정이 새 설정을 덮지 않게 한다.
    /// 시작 번호가 아니라 넘긴 번호와 비교해, 새 실행이 실패해도 앞선 실행의 정책(언어와 관계없다)은 넘긴다.
    private var deliveredGeneration = 0
    /// 다음 `.active` 에서 실행할지. 첫 실행도 실행하므로 `true` 로 시작한다.
    private var needsRefresh = true
    /// 마지막으로 시작한 실행. **테스트 전용**: 테스트가 실행이 끝나기를 기다릴 때만 읽는다. 운영 코드는 읽지 않는다
    /// (결과를 기다리지 않는 것이 이 타입의 계약이다).
    private(set) var lastRefresh: Task<Void, Never>?

    init(
        configRepository: any ConfigRepository,
        preparer: any DailyContentPreparing,
        languageRepository: any AppLanguageRepository,
        isEnabled: Bool = true,
        deliverConfig: @escaping @MainActor (AppConfig) -> Void = { _ in }
    ) {
        self.configRepository = configRepository
        self.preparer = preparer
        self.languageRepository = languageRepository
        self.isEnabled = isEnabled
        self.deliverConfig = deliverConfig
    }

    func scenePhaseChanged(to phase: ScenePhase) {
        guard isEnabled else { return }
        switch phase {
        case .background:
            needsRefresh = true
        case .active where needsRefresh:
            needsRefresh = false
            refresh()
        case .active, .inactive:
            return
        @unknown default:
            return
        }
    }

    /// 활성화와 관계없이 지금 실행한다. 앱 언어를 바꿔 그 언어의 설정과 하루치가 필요할 때 부른다.
    ///
    /// 설정은 항상 지금 언어로 받는다. 하루치 준비는 진행 중인 준비가 있으면 언어가 달라도 거기에 합류한다
    /// (`DailyContentPreparer` 의 규칙). 그래서 첫 실행 준비 중에 언어를 바꾸면 새 언어의 하루치는 받지 않고,
    /// 화면이 나타날 때 그 언어로 직접 받는다. 다음 활성화 실행 시점(`needsRefresh`)은 바꾸지 않는다.
    func refreshNow() {
        guard isEnabled else { return }
        refresh()
    }

    private func refresh() {
        let language = languageRepository.currentLanguage()
        let configRepository = configRepository
        let preparer = preparer
        generation += 1
        let current = generation
        lastRefresh = Task {
            async let config = Self.refreshConfig(configRepository, language: language)
            // 하루치 준비는 겹쳐 불려도 진행 중인 것에 합류한다.
            async let prepared: Void = preparer.prepare(language: language)
            // 하루치를 기다리지 않고 넘겨 강제 업데이트가 바로 뜨게 한다.
            if let config = await config, current > deliveredGeneration {
                deliveredGeneration = current
                deliverConfig(config)
            }
            await prepared
        }
    }

    private nonisolated static func refreshConfig(
        _ repository: any ConfigRepository,
        language: AppLanguage
    ) async -> AppConfig? {
        do {
            return try await repository.refreshConfig(language: language)
        } catch {
            // Repository 가 보고했다. 화면은 저장된 마지막 설정을 쓴다.
            return nil
        }
    }
}
