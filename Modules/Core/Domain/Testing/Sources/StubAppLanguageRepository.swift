//
//  StubAppLanguageRepository.swift
//  DomainTesting
//

import Domain
import os

/// 메모리에 언어를 두는 `AppLanguageRepository`. `setLanguage` 로 바꾼 값을 그대로 돌려준다.
///
/// 프로토콜이 동기라 actor 대신 락으로 감싼다(`Mutex` 는 iOS 18 부터).
public final class StubAppLanguageRepository: AppLanguageRepository {
    private let storage: OSAllocatedUnfairLock<AppLanguage>

    public init(language: AppLanguage = .fallback) {
        storage = OSAllocatedUnfairLock(initialState: language)
    }

    public func currentLanguage() -> AppLanguage {
        storage.withLock { $0 }
    }

    public func setLanguage(_ language: AppLanguage) {
        storage.withLock { $0 = language }
    }
}
