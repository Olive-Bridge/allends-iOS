//
//  LocalPinnedCountryRepository.swift
//  Data
//

import Diagnostics
import Domain
import Persistence

/// 기기 안 키-값 저장소(UserDefaults)에 고정한 나라를 두는 `PinnedCountryRepository` 구현.
///
/// 보고 규칙: 저장값을 해석하지 못하면 `reportPersistenceFailure(_:)` 로 보고하고 빈 목록으로 읽는다.
/// 쓰기는 늘 목록 전체를 바꾸므로 읽기 실패와 관계없이 쓴다.
public struct LocalPinnedCountryRepository: PinnedCountryRepository {
    private let store: any KeyValueStore
    private let reporter: any DiagnosticReporting

    public init(store: any KeyValueStore, reporter: any DiagnosticReporting) {
        self.store = store
        self.reporter = reporter
    }

    public func pinnedISO2s() -> [String] {
        do {
            return try store.value(for: SettingKeys.pinnedCountries)
        } catch {
            reporter.reportPersistenceFailure(error)
            return []
        }
    }

    public func setPinned(_ iso2s: [String]) {
        var seen = Set<String>()
        let unique = iso2s.filter { seen.insert($0).inserted }
        do {
            try store.setValue(unique, for: SettingKeys.pinnedCountries)
        } catch {
            // [String] 의 JSON 인코딩은 실제로 실패하지 않는다. 키 타입이 바뀌어도 빠뜨리지 않게 보고한다.
            reporter.reportPersistenceFailure(error)
        }
    }
}

private enum SettingKeys {
    static let pinnedCountries = SettingKey<[String]>(name: "pinnedCountries", defaultValue: [])
}
