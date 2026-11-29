//
//  CountryDetailViewModelTests.swift
//  WorldTests
//

import Domain
import DomainTesting
import Testing
@testable import World

@MainActor
@Suite("CountryDetailViewModel")
struct CountryDetailViewModelTests {
    private let repository = StubCountryRepository()
    private let preferences = StubAppPreferences(language: .korean)

    @Test("서버 값을 보인다")
    func load_server_showsDetail() async {
        await repository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP")))
    }

    @Test("서버가 실패해도 저장본이 있으면 저장본을 둔다")
    func load_serverFailsWithCache_keepsCached() async {
        await repository.setCachedDetail(.sample(iso2: "JP"), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .loaded(.sample(iso2: "JP")))
    }

    @Test("저장본도 서버도 없으면 실패다")
    func load_noCacheAndServerFails_fails() async {
        let viewModel = makeViewModel(iso2: "JP")

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    @Test("화면이 사라져 취소된 읽기가 실패하면 실패 화면으로 바꾸지 않는다")
    func load_cancelledFailure_staysLoading() async {
        let viewModel = makeViewModel(iso2: "JP")
        // 테스트는 메인 액터에서 돌아 이 작업은 아래 await 전까지 시작하지 않는다. 취소가 늘 먼저 걸린다.
        let load = Task { await viewModel.load() }
        load.cancel()

        await load.value

        #expect(viewModel.state == .loading)
    }

    @Test("앱 언어가 바뀌면 새 언어로 다시 읽는다")
    func load_languageChanged_requestsNewLanguage() async {
        await repository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")
        await viewModel.load()

        preferences.setLanguage(.english)
        await viewModel.load()

        #expect(await repository.detailLanguages.last == .english)
    }

    @Test("앱 언어가 바뀐 뒤 새 언어를 받지 못하면 이전 언어 상세를 두지 않는다")
    func load_languageChangedAndFails_doesNotKeepOldLanguage() async {
        await repository.setRefreshedDetail(.success(.sample(iso2: "JP")), iso2: "JP")
        let viewModel = makeViewModel(iso2: "JP")
        await viewModel.load()

        await repository.setRefreshedDetail(.failure(.unavailable), iso2: "JP")
        preferences.setLanguage(.english)
        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    private func makeViewModel(iso2: String) -> CountryDetailViewModel {
        CountryDetailViewModel(iso2: iso2, countryRepository: repository, preferences: preferences)
    }
}
