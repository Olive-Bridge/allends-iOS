//
//  StubCurrentDateProvider.swift
//  DomainTesting
//

import Domain
import os

/// 정해진 날짜를 오늘로 돌려주는 `CurrentDateProviding`. `setToday(_:)` 로 날짜가 바뀐 상황을 만든다.
///
/// 프로토콜이 동기라 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class StubCurrentDateProvider: CurrentDateProviding {
    private let date: OSAllocatedUnfairLock<LocalDate>

    public init(today: LocalDate) {
        date = OSAllocatedUnfairLock(initialState: today)
    }

    public func today() -> LocalDate {
        date.withLock { $0 }
    }

    public func setToday(_ today: LocalDate) {
        date.withLock { $0 = today }
    }
}
