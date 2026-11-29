//
//  StubTodayRepository.swift
//  DomainTesting
//

import Domain

/// 날짜별로 정해 둔 값을 돌려주는 `TodayRepository`. 정하지 않은 날의 서버 요청은 `.unavailable` 로 실패한다.
public actor StubTodayRepository: TodayRepository {
    private var cached: [LocalDate: TodayCountry]
    private var refreshed: [LocalDate: Result<TodayCountry, TodayError>]
    /// `refreshCountry` 로 요청한 날짜. 순서대로 쌓인다.
    public private(set) var refreshRequests: [LocalDate] = []
    /// `refreshCountry` 가 답하기 직전에 부른다. 서버를 기다리는 동안의 화면 상태를 확인할 때 쓴다.
    private var onRefresh: (@Sendable () async -> Void)?

    public init(
        cached: [LocalDate: TodayCountry] = [:],
        refreshed: [LocalDate: Result<TodayCountry, TodayError>] = [:]
    ) {
        self.cached = cached
        self.refreshed = refreshed
    }

    public func setCached(_ country: TodayCountry?, on date: LocalDate) {
        cached[date] = country
    }

    public func setRefreshed(_ result: Result<TodayCountry, TodayError>, on date: LocalDate) {
        refreshed[date] = result
    }

    public func setOnRefresh(_ hook: @escaping @Sendable () async -> Void) {
        onRefresh = hook
    }

    public func cachedCountry(on date: LocalDate) -> TodayCountry? {
        cached[date]
    }

    public func refreshCountry(on date: LocalDate) async throws(TodayError) -> TodayCountry {
        refreshRequests.append(date)
        await onRefresh?()
        return try (refreshed[date] ?? .failure(.unavailable)).get()
    }
}
