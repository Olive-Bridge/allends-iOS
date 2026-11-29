//
//  CountryDetailViewModel.swift
//  World
//

import Domain
import Observation

/// 국가 상세의 상태. 저장본을 먼저 보이고 서버에서 다시 받는다.
///
/// 앱 언어가 바뀌어 다시 읽으면 이전 언어의 상세는 저장본이 없는 것과 같다(불러오는 중부터 다시).
@MainActor
@Observable
public final class CountryDetailViewModel {
    public enum State: Equatable, Sendable {
        case loading
        case loaded(CountryDetail)
        case failed
    }

    public let iso2: String
    public private(set) var state = State.loading

    @ObservationIgnored private let countryRepository: any CountryRepository
    @ObservationIgnored private let preferences: any AppPreferencesControlling
    /// 보이는 상세를 읽은 언어.
    @ObservationIgnored private var loadedLanguage: AppLanguage?
    /// 마지막으로 시작한 읽기. 겹쳐 불리면 나중 것의 결과만 쓴다.
    @ObservationIgnored private var generation = 0

    public init(iso2: String, countryRepository: any CountryRepository, preferences: any AppPreferencesControlling) {
        self.iso2 = iso2
        self.countryRepository = countryRepository
        self.preferences = preferences
    }

    public func load() async {
        generation += 1
        let current = generation
        let language = preferences.language
        if loadedLanguage != language {
            state = .loading
            loadedLanguage = nil
        }

        if loadedLanguage == nil {
            let cached = await countryRepository.cachedDetail(iso2: iso2, language: language)
            if let cached, current == generation {
                show(cached, language: language)
            }
        }

        do {
            let detail = try await countryRepository.refreshDetail(iso2: iso2, language: language)
            guard current == generation else { return }
            show(detail, language: language)
        } catch {
            // Repository 가 보고했다. 저장본이 있으면 그대로 둔다.
            // 화면이 사라져 `.task` 가 취소된 실패면 불러오는 중으로 둔다. 다시 나타날 때 처음부터 읽는다.
            guard current == generation, loadedLanguage == nil, !Task.isCancelled else { return }
            state = .failed
        }
    }

    private func show(_ detail: CountryDetail, language: AppLanguage) {
        state = .loaded(detail)
        loadedLanguage = language
    }
}
