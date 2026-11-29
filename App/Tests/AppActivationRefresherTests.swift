//
//  AppActivationRefresherTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Domain
import DomainTesting
import Foundation
import os
import SwiftUI
import Testing

@MainActor
@Suite("AppActivationRefresher")
struct AppActivationRefresherTests {
    private let config = SpyConfigRepository()
    private let preparer = SpyDailyContentPreparer()

    @Test("첫 활성화에 설정 받기와 하루치 준비를 앱 언어로 한 번씩 실행한다")
    func firstActive_refreshesOnceWithLanguage() async {
        let refresher = makeRefresher(language: .french)

        refresher.scenePhaseChanged(to: .active)
        await refresher.lastRefresh?.value

        #expect(config.languages == [.french])
        #expect(await preparer.languages == [.french])
    }

    @Test("inactive 를 거쳐 다시 active 가 되면 실행하지 않는다")
    func activeAfterInactive_doesNotRefreshAgain() async {
        let refresher = makeRefresher()

        for phase in [ScenePhase.active, .inactive, .active] {
            refresher.scenePhaseChanged(to: phase)
        }
        await refresher.lastRefresh?.value

        #expect(config.languages.count == 1)
    }

    @Test("백그라운드에서 돌아오면 다시 실행한다")
    func activeAfterBackground_refreshesAgain() async {
        let refresher = makeRefresher()

        for phase in [ScenePhase.active, .inactive, .background, .inactive, .active] {
            refresher.scenePhaseChanged(to: phase)
            await refresher.lastRefresh?.value
        }

        #expect(await preparer.languages.count == 2)
    }

    @Test("active 가 되기 전에는 실행하지 않는다")
    func inactiveOnly_doesNotRefresh() {
        let refresher = makeRefresher()

        refresher.scenePhaseChanged(to: .inactive)

        #expect(refresher.lastRefresh == nil)
    }

    @Test("꺼져 있으면(테스트 호스트) 활성화돼도 실행하지 않는다")
    func disabled_doesNotRefresh() {
        let refresher = makeRefresher(isEnabled: false)

        refresher.scenePhaseChanged(to: .active)

        #expect(refresher.lastRefresh == nil)
    }

    @Test("지금 실행하면 활성화와 관계없이 바뀐 앱 언어로 실행한다")
    func refreshNow_refreshesWithCurrentLanguage() async {
        let languages = StubAppLanguageRepository(language: .korean)
        let refresher = makeRefresher(languageRepository: languages)
        refresher.scenePhaseChanged(to: .active)
        await refresher.lastRefresh?.value

        languages.setLanguage(.spanish)
        refresher.refreshNow()
        await refresher.lastRefresh?.value

        #expect(config.languages == [.korean, .spanish])
    }

    @Test("꺼져 있으면(테스트 호스트) 지금 실행도 하지 않는다")
    func refreshNow_disabled_doesNotRefresh() {
        let refresher = makeRefresher(isEnabled: false)

        refresher.refreshNow()

        #expect(refresher.lastRefresh == nil)
    }

    private func makeRefresher(
        languageRepository: StubAppLanguageRepository,
        isEnabled: Bool = true
    ) -> AppActivationRefresher {
        AppActivationRefresher(
            configRepository: config,
            preparer: preparer,
            languageRepository: languageRepository,
            isEnabled: isEnabled
        )
    }

    private func makeRefresher(language: AppLanguage = .korean, isEnabled: Bool = true) -> AppActivationRefresher {
        AppActivationRefresher(
            configRepository: config,
            preparer: preparer,
            languageRepository: StubAppLanguageRepository(language: language),
            isEnabled: isEnabled
        )
    }
}

/// `refreshConfig` 의 언어를 기록하는 `ConfigRepository`. 동기 요구 사항이 있어 actor 대신 락을 쓴다.
private final class SpyConfigRepository: ConfigRepository {
    private let storage = OSAllocatedUnfairLock<[AppLanguage]>(initialState: [])

    var languages: [AppLanguage] {
        storage.withLock { $0 }
    }

    func cachedConfig() async -> AppConfig? {
        nil
    }

    func refreshConfig(language: AppLanguage) async throws(ConfigError) -> AppConfig {
        storage.withLock { $0.append(language) }
        return AppConfig(update: nil, notices: [])
    }

    func visibleNotices(in config: AppConfig, now _: Date) -> [Notice] {
        config.notices
    }

    func dismissNotice(id _: Int) {}
}

/// `prepare` 의 언어를 기록하는 `DailyContentPreparing`.
private actor SpyDailyContentPreparer: DailyContentPreparing {
    private(set) var languages: [AppLanguage] = []

    func prepare(language: AppLanguage) {
        languages.append(language)
    }
}
