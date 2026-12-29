//
//  CountrySection.swift
//  World
//

import CountryProfile
import Foundation

/// 색인 키 하나의 나라 묶음.
struct CountrySection: Identifiable, Hashable {
    let key: String
    let iso2s: [String]

    var id: String {
        key
    }

    /// `locale` 의 사전순으로 정렬해 색인 키별로 묶는다. 키 순서는 `keys` 를 따르고, 그 밖의 키는 정렬해 맨 뒤에 둔다.
    ///
    /// 병음으로 바꾼 이름의 `IndexKey.key(for:)` 는 원래 이름의 키와 같으므로, 묶을 때도 정렬용 이름을 써서 변환을 한 번만 한다.
    /// 이름은 나라마다 한 번만 구한다(정렬 비교마다 `Locale` 을 다시 찾지 않도록).
    /// - Parameter locale: 앱 언어. 기기 언어와 다를 수 있어 `localizedStandardCompare` 대신 직접 넘긴다.
    static func make(
        iso2s: [String],
        keys: [String],
        locale: Locale,
        name: (String) -> String
    ) -> [CountrySection] {
        let named = iso2s.map { iso2 in
            let name = name(iso2)
            return (iso2: iso2, name: name, sortName: CountryNameCollation.sortName(for: name, locale: locale))
        }
        let sorted = named.sorted {
            CountryNameCollation.isOrdered($0.sortName, before: $1.sortName, locale: locale)
        }
        let grouped = Dictionary(grouping: sorted) { IndexKey.key(for: $0.sortName) }
        let ordered = keys + grouped.keys.filter { !keys.contains($0) }.sorted()
        return ordered.compactMap { key in
            grouped[key].map { CountrySection(key: key, iso2s: $0.map(\.iso2)) }
        }
    }
}
