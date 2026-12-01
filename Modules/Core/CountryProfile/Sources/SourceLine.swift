//
//  SourceLine.swift
//  CountryProfile
//

import DesignSystem
import Domain
import Foundation

/// 출처 줄("출처: A, B · 작성일 2026. 11. 26.") 만들기.
nonisolated enum SourceLine {
    /// 출처와 작성일 중 있는 것만 쓴다. 둘 다 없으면 `nil`(줄을 숨긴다).
    static func text(sources: [String], date: String?) -> String? {
        let joined = joinedSources(sources)
        switch (joined.isEmpty, date) {
        case (true, nil):
            return nil
        case let (true, date?):
            return String(localized: "작성일 \(date)", bundle: .localizedModule)
        case (false, nil):
            return String(localized: "출처: \(joined)", bundle: .localizedModule)
        case let (false, date?):
            return String(localized: "출처: \(joined) · 작성일 \(date)", bundle: .localizedModule)
        }
    }

    /// 출처를 잇는다. 서버는 출처를 언어마다 따로 두지 않고 마지막 출처 끝에 " 외"를 붙여 보낸다.
    /// 그 " 외"는 떼고 목록 전체에 앱 언어의 "외" 표기를 붙인다.
    static func joinedSources(_ sources: [String]) -> String {
        var names = sources
        guard let last = names.last, last.hasSuffix(othersSuffix) else {
            return names.joined(separator: separator)
        }
        let name = String(last.dropLast(othersSuffix.count)).trimmingCharacters(in: .whitespaces)
        names.removeLast()
        if !name.isEmpty {
            names.append(name)
        }
        let joined = names.joined(separator: separator)
        guard !joined.isEmpty else {
            return joined
        }
        return String(localized: "\(joined) 외", bundle: .localizedModule)
    }

    /// 작성일 표기. `LocalDate` 는 그레고리력 날짜이므로 그레고리력으로 `Date` 를 만들고,
    /// 표시 달력(불력·일본력 등)은 `locale` 이 정한다.
    ///
    /// 만들 때와 쓸 때 같은 `timeZone` 의 정오를 쓰므로 어느 시간대에서도 날짜가 밀리지 않는다.
    static func formattedDate(
        _ date: LocalDate,
        locale: Locale = AppLocalization.locale,
        timeZone: TimeZone = .current
    ) -> String? {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = timeZone
        let components = DateComponents(year: date.year, month: date.month, day: date.day, hour: noon)
        let style = Date.FormatStyle(
            date: .numeric,
            time: .omitted,
            locale: locale,
            calendar: locale.calendar,
            timeZone: timeZone
        )
        return gregorian.date(from: components)?.formatted(style)
    }

    private static let separator = ", "
    /// 서버 출처 끝의 "외" 표기. 앞의 공백까지 뗀다.
    private static let othersSuffix = " 외"
    /// 시간대 차이로 날짜가 바뀌지 않도록 정오로 둔다.
    private static let noon = 12
}
