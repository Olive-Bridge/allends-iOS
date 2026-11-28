//
//  LocalDate.swift
//  Domain
//

import Foundation

/// 시간대 없는 달력 날짜(그레고리력). 서버의 `format: date`(`yyyy-MM-dd`)와 같은 값이다.
///
/// 오늘의 나라는 기기 현지 날짜로 고른다. `Date` 는 시각이라 시간대에 따라 날짜가 달라지므로,
/// 날짜를 정한 뒤에는 이 값으로만 다룬다. 오늘 날짜는 `CurrentDateProviding` 이 준다.
public struct LocalDate: Hashable, Comparable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    /// 달력에 있는 날짜만 만든다. 예: 2월 30일은 `nil`.
    public init?(year: Int, month: Int, day: Int) {
        let components = DateComponents(year: year, month: month, day: day)
        guard
            let date = Self.calendar.date(from: components),
            Self.calendar.dateComponents([.year, .month, .day], from: date) == components
        else {
            return nil
        }
        self.year = year
        self.month = month
        self.day = day
    }

    /// `yyyy-MM-dd` 문자열을 해석한다. 다른 형식이거나 달력에 없는 날짜면 `nil`.
    public init?(string: String) {
        let parts = string.split(separator: Format.separator, omittingEmptySubsequences: false)
        guard
            parts.count == Format.digitCounts.count,
            zip(parts, Format.digitCounts).allSatisfy({ part, count in
                part.count == count && part.allSatisfy(\.isASCII) && part.allSatisfy(\.isNumber)
            }),
            let year = Int(parts[0]),
            let month = Int(parts[1]),
            let dayPart = parts.last,
            let day = Int(dayPart)
        else {
            return nil
        }
        self.init(year: year, month: month, day: day)
    }

    /// `date` 가 `calendar`(시간대 포함)에서 속한 날짜.
    public init(date: Date, calendar: Calendar) {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        guard
            let year = components.year,
            let month = components.month,
            let day = components.day,
            let local = LocalDate(year: year, month: month, day: day)
        else {
            preconditionFailure("달력이 연·월·일을 모두 돌려주지 않았다: \(components)")
        }
        self = local
    }

    /// `yyyy-MM-dd`.
    public var string: String {
        String(format: Format.pattern, year, month, day)
    }

    /// `days` 일 뒤(음수면 앞)의 날짜.
    public func adding(days: Int) -> LocalDate {
        guard
            let start = Self.calendar.date(from: DateComponents(year: year, month: month, day: day)),
            let moved = Self.calendar.date(byAdding: .day, value: days, to: start)
        else {
            preconditionFailure("그레고리력 날짜 계산이 실패했다: \(string) + \(days)")
        }
        return LocalDate(date: moved, calendar: Self.calendar)
    }

    public static func < (lhs: LocalDate, rhs: LocalDate) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    /// 날짜 계산용 달력. 시간대가 고정되어 일광 절약 시간에 흔들리지 않는다.
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        guard let utc = TimeZone(identifier: Format.calculationTimeZone) else {
            preconditionFailure("\(Format.calculationTimeZone) 시간대가 없다")
        }
        calendar.timeZone = utc
        return calendar
    }()
}

extension LocalDate: Codable {
    /// `yyyy-MM-dd` 문자열 하나로 저장한다.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)
        guard let date = LocalDate(string: string) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: Format.decodingFailure)
        }
        self = date
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(string)
    }
}

private enum Format {
    static let separator: Character = "-"
    /// 연·월·일 자릿수.
    static let yearDigits = 4
    static let monthDigits = 2
    static let dayDigits = 2
    static let digitCounts = [yearDigits, monthDigits, dayDigits]
    static let pattern = "%04d-%02d-%02d"
    static let calculationTimeZone = "UTC"
    static let decodingFailure = "yyyy-MM-dd 형식이 아니다"
}
