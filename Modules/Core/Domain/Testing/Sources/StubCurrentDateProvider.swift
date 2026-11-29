//
//  StubCurrentDateProvider.swift
//  DomainTesting
//

import Domain
import os

/// 정해진 날짜를 오늘로 돌려주는 `CurrentDateProviding`. `setToday(_:)` 로 날짜가 바뀐 상황을 만든다.
///
/// UTC 날짜는 따로 주지 않으면 현지 날짜와 같다(시간대 차이가 없는 기기).
/// 프로토콜이 동기라 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class StubCurrentDateProvider: CurrentDateProviding {
    private let dates: OSAllocatedUnfairLock<(local: LocalDate, utc: LocalDate?)>

    public init(today: LocalDate, utcToday: LocalDate? = nil) {
        dates = OSAllocatedUnfairLock(initialState: (today, utcToday))
    }

    public func today() -> LocalDate {
        dates.withLock { $0.local }
    }

    public func utcToday() -> LocalDate {
        dates.withLock { $0.utc ?? $0.local }
    }

    public func setToday(_ today: LocalDate) {
        dates.withLock { $0.local = today }
    }
}
