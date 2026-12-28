//
//  CountryNameOrder.swift
//  MyPrayer
//

import CountryProfile
import Domain
import Foundation

/// 나라를 앱 언어의 이름순으로 늘어놓는다. 순서는 세계 탭과 같다(`CountryNameCollation`).
enum CountryNameOrder {
    struct Entry: Hashable {
        let iso2: String
        let name: String
    }

    /// 이름은 나라마다 한 번만 구한다.
    /// - Parameter locale: 앱 언어. 기기 언어와 다를 수 있어 직접 넘긴다.
    static func sorted(_ iso2s: [String], locale: Locale) -> [Entry] {
        iso2s
            .map { iso2 in
                let name = CountryDetail.displayName(iso2: iso2, locale: locale)
                return (
                    entry: Entry(iso2: iso2, name: name),
                    sortName: CountryNameCollation.sortName(for: name, locale: locale)
                )
            }
            .sorted { CountryNameCollation.isOrdered($0.sortName, before: $1.sortName, locale: locale) }
            .map(\.entry)
    }
}
