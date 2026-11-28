//
//  CountryRepository.swift
//  Domain
//

/// 나라 목록과 나라 상세. 저장본과 서버를 나누는 규칙은 `TodayRepository` 와 같다.
public protocol CountryRepository: Sendable {
    /// 기기에 저장된 나라 목록. 없거나 읽지 못하면 `nil`.
    func cachedCountries() async -> [CountrySummary]?
    /// 서버에서 나라 목록을 받아 저장하고 돌려준다.
    func refreshCountries() async throws(CountryError) -> [CountrySummary]
    /// 기기에 저장된 나라 상세(언어별). 없거나 읽지 못하면 `nil`.
    func cachedDetail(iso2: String, language: AppLanguage) async -> CountryDetail?
    /// 서버에서 나라 상세를 받아 저장하고 돌려준다. 본문 언어는 `content.language` 가 실제 값이다.
    func refreshDetail(iso2: String, language: AppLanguage) async throws(CountryError) -> CountryDetail
}
