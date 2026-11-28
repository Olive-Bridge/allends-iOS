//
//  StubCurrentDateProvider.swift
//  DomainTesting
//

import Domain

/// 정해진 날짜를 오늘로 돌려주는 `CurrentDateProviding`.
public struct StubCurrentDateProvider: CurrentDateProviding {
    private let date: LocalDate

    public init(today: LocalDate) {
        date = today
    }

    public func today() -> LocalDate {
        date
    }
}
