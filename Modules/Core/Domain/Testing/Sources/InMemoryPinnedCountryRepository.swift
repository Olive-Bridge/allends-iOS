//
//  InMemoryPinnedCountryRepository.swift
//  DomainTesting
//

import Domain
import os

/// 메모리에 고정한 나라를 두는 `PinnedCountryRepository`. 실제 구현처럼 순서를 지키고 중복을 없앤다.
///
/// 프로토콜이 동기라 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class InMemoryPinnedCountryRepository: PinnedCountryRepository {
    private let storage: OSAllocatedUnfairLock<[String]>

    public init(pinned: [String] = []) {
        storage = OSAllocatedUnfairLock(initialState: pinned)
    }

    public func pinnedISO2s() -> [String] {
        storage.withLock { $0 }
    }

    public func setPinned(_ iso2s: [String]) {
        var seen = Set<String>()
        let unique = iso2s.filter { seen.insert($0).inserted }
        storage.withLock { $0 = unique }
    }
}
