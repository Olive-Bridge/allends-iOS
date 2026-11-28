//
//  CountrySection.swift
//  World
//

import Foundation

/// 색인 키 하나의 나라 묶음.
struct CountrySection: Identifiable, Hashable {
    let key: String
    let iso2s: [String]

    var id: String {
        key
    }

    /// 이름순으로 정렬해 색인 키별로 묶는다. 키 순서는 `keys` 를 따르고, 그 밖의 키는 정렬해 맨 뒤에 둔다.
    ///
    /// 이름은 나라마다 한 번만 구한다(정렬 비교마다 `Locale` 을 다시 찾지 않도록).
    static func make(iso2s: [String], keys: [String], name: (String) -> String) -> [CountrySection] {
        let named = iso2s.map { (iso2: $0, name: name($0)) }
        let sorted = named.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        let grouped = Dictionary(grouping: sorted) { IndexKey.key(for: $0.name) }
        let ordered = keys + grouped.keys.filter { !keys.contains($0) }.sorted()
        return ordered.compactMap { key in
            grouped[key].map { CountrySection(key: key, iso2s: $0.map(\.iso2)) }
        }
    }
}
