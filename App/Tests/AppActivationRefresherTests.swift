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

    @Test("받은 설정을 게이트에 넘긴다")
    func refresh_deliversConfig() async {
        var delivered: [AppConfig] = []
        let refresher = AppActivationRefresher(
            configRepository: config,
            preparer: preparer,
            languageRepository: StubAppLanguageRepository(language: .korean),
            deliverConfig: { delivered.append($0) }
        )

        refresher.scenePhaseChanged(to: .active)
        await refresher.lastRefresh?.value

        #expect(delivered == [SpyConfigRepository.config])
    }

    @Test("설정 받기가 실패하면 넘기지 않는다")
    func refresh_failure_deliversNothing() async {
        var delivered: [AppConfig] = []
        let refresher = AppActivationRefresher(
            configRepository: StubConfigRepository(refreshed: .failure(.unavailable)),
            preparer: preparer,
            languageRepository: StubAppLanguageRepository(language: .korean),
            deliverConfig: { delivered.append($0) }
        )

        refresher.scenePhaseChanged(to: .active)
        await refresher.lastRefresh?.value

        #expect(delivered.isEmpty)
    }

    @Test("앞선 실행이 늦게 끝나면 그 설정은 넘기지 않는다(언어를 바꾼 뒤 이전 언어 공지가 덮지 않게)")
    func refresh_supersededRun_isNotDelivered() async {
        let gated = GatedConfigRepository(languages: [.korean, .french])
        let languages = StubAppLanguageRepository(language: .korean)
        var delivered: [AppConfig] = []
        let refresher = AppActivationRefresher(
            configRepository: gated,
            preparer: preparer,
            languageRepository: languages,
            deliverConfig: { delivered.append($0) }
        )
        refresher.scenePhaseChanged(to: .active)
        let first = refresher.lastRefresh
        languages.setLanguage(.french)
        refresher.refreshNow()

        gated.release(.french)
        await refresher.lastRefresh?.value
        gated.release(.korean)
        await first?.value

        #expect(delivered == [GatedConfigRepository.config(for: .french)])
    }

    @Test("새 실행이 실패하면 늦게 끝난 앞선 실행의 설정을 넘긴다(업데이트 정책은 언어와 관계없다)")
    func refresh_newerRunFails_deliversOlderConfig() async {
        let gated = GatedConfigRepository(languages: [.korean, .french], failing: [.french])
        let languages = StubAppLanguageRepository(language: .korean)
        var delivered: [AppConfig] = []
        let refresher = AppActivationRefresher(
            configRepository: gated,
            preparer: preparer,
            languageRepository: languages,
            deliverConfig: { delivered.append($0) }
        )
        refresher.scenePhaseChanged(to: .active)
        let first = refresher.lastRefresh
        languages.setLanguage(.french)
        refresher.refreshNow()

        gated.release(.french)
        await refresher.lastRefresh?.value
        gated.release(.korean)
        await first?.value

        #expect(delivered == [GatedConfigRepository.config(for: .korean)])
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
    static let config = AppConfig(update: nil, notices: [])

    private let storage = OSAllocatedUnfairLock<[AppLanguage]>(initialState: [])

    var languages: [AppLanguage] {
        storage.withLock { $0 }
    }

    func cachedConfig() async -> AppConfig? {
        nil
    }

    func refreshConfig(language: AppLanguage) async throws(ConfigError) -> AppConfig {
        storage.withLock { $0.append(language) }
        return Self.config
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

/// 테스트가 풀어 줄 때까지 언어별로 `refreshConfig` 를 붙잡는 `ConfigRepository`. 끝나는 순서를 테스트가 정한다.
///
/// 언어 하나에 관문 하나다. 한 번 풀면 그 언어의 다음 요청은 바로 끝난다. 실패로 끝낼 언어도 정할 수 있다.
private final class GatedConfigRepository: ConfigRepository {
    private let gates: [AppLanguage: AsyncStream<Void>]
    private let continuations: [AppLanguage: AsyncStream<Void>.Continuation]
    private let failing: Set<AppLanguage>

    /// - Parameter failing: 풀어 준 뒤 실패로 끝낼 언어.
    init(languages: [AppLanguage], failing: Set<AppLanguage> = []) {
        var gates: [AppLanguage: AsyncStream<Void>] = [:]
        var continuations: [AppLanguage: AsyncStream<Void>.Continuation] = [:]
        for language in languages {
            let (stream, continuation) = AsyncStream<Void>.makeStream()
            gates[language] = stream
            continuations[language] = continuation
        }
        self.gates = gates
        self.continuations = continuations
        self.failing = failing
    }

    /// 언어마다 다른 설정. 공지 제목에 언어를 넣어 구분한다.
    static func config(for language: AppLanguage) -> AppConfig {
        AppConfig(
            update: nil,
            notices: [
                Notice(
                    id: 1,
                    title: language.rawValue,
                    body: "",
                    url: nil,
                    isDismissible: true,
                    startsAt: Date(timeIntervalSince1970: 0),
                    endsAt: nil
                ),
            ]
        )
    }

    func release(_ language: AppLanguage) {
        continuations[language]?.finish()
    }

    func cachedConfig() async -> AppConfig? {
        nil
    }

    func refreshConfig(language: AppLanguage) async throws(ConfigError) -> AppConfig {
        if let gate = gates[language] {
            for await _ in gate {}
        }
        if failing.contains(language) {
            throw .unavailable
        }
        return Self.config(for: language)
    }

    func visibleNotices(in config: AppConfig, now _: Date) -> [Notice] {
        config.notices
    }

    func dismissNotice(id _: Int) {}
}
