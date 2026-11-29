//
//  StubCountryRepository.swift
//  DomainTesting
//

import Domain

/// 정해 둔 값을 돌려주는 `CountryRepository`. 상세는 나라 코드로만 찾고 언어는 기록만 한다.
///
/// 정하지 않은 서버 요청은 `.unavailable` 로 실패한다.
public actor StubCountryRepository: CountryRepository {
    private var cachedList: [CountrySummary]?
    private var refreshedList: Result<[CountrySummary], CountryError>
    private var cachedDetails: [String: CountryDetail]
    private var refreshedDetails: [String: Result<CountryDetail, CountryError>]
    /// `cachedDetail`·`refreshDetail` 로 요청한 언어. 순서대로 쌓인다.
    public private(set) var detailLanguages: [AppLanguage] = []
    /// `refreshCountries` 로 요청한 횟수.
    public private(set) var refreshCountriesCount = 0
    /// `refreshCountries` 가 답하기 직전에 부른다. 서버를 기다리는 동안의 화면 상태를 확인할 때 쓴다.
    private var onRefreshCountries: (@Sendable () async -> Void)?

    public init(
        cachedCountries: [CountrySummary]? = nil,
        refreshedCountries: Result<[CountrySummary], CountryError> = .failure(.unavailable),
        cachedDetails: [String: CountryDetail] = [:],
        refreshedDetails: [String: Result<CountryDetail, CountryError>] = [:]
    ) {
        cachedList = cachedCountries
        refreshedList = refreshedCountries
        self.cachedDetails = cachedDetails
        self.refreshedDetails = refreshedDetails
    }

    public func setRefreshedCountries(_ result: Result<[CountrySummary], CountryError>) {
        refreshedList = result
    }

    public func setOnRefreshCountries(_ hook: @escaping @Sendable () async -> Void) {
        onRefreshCountries = hook
    }

    public func setCachedDetail(_ detail: CountryDetail?, iso2: String) {
        cachedDetails[iso2] = detail
    }

    public func setRefreshedDetail(_ result: Result<CountryDetail, CountryError>, iso2: String) {
        refreshedDetails[iso2] = result
    }

    public func cachedCountries() -> [CountrySummary]? {
        cachedList
    }

    public func refreshCountries() async throws(CountryError) -> [CountrySummary] {
        refreshCountriesCount += 1
        await onRefreshCountries?()
        return try refreshedList.get()
    }

    public func cachedDetail(iso2: String, language: AppLanguage) -> CountryDetail? {
        detailLanguages.append(language)
        return cachedDetails[iso2]
    }

    public func refreshDetail(iso2: String, language: AppLanguage) throws(CountryError) -> CountryDetail {
        detailLanguages.append(language)
        return try (refreshedDetails[iso2] ?? .failure(.unavailable)).get()
    }
}
