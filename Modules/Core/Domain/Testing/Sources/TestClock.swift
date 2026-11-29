//
//  TestClock.swift
//  DomainTesting
//

import Foundation
import os

/// 테스트가 직접 움직이는 시계. 시작은 1970-01-01 이다. ViewModel 의 `now` 에 `{ clock.now }` 로 넘긴다.
///
/// 시계가 동기 클로저로 읽히므로 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class TestClock: Sendable {
    private let current = OSAllocatedUnfairLock(initialState: Date(timeIntervalSince1970: 0))

    public init() {}

    public var now: Date {
        current.withLock { $0 }
    }

    /// `interval` 만큼 옮긴다. 음수면 시계를 되돌린 것이다.
    public func advance(by interval: TimeInterval) {
        current.withLock { $0 += interval }
    }
}
