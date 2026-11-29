//
//  ReminderTime.swift
//  Domain
//

/// 기도 알림 시각(시·분). 날짜와 시간대는 없다. 예약할 때 기기 현지 날짜에 붙인다.
public struct ReminderTime: Hashable, Comparable, Codable, Sendable {
    /// 0~23.
    public let hour: Int
    /// 0~59.
    public let minute: Int

    /// 범위 밖의 시·분은 `nil`.
    public init?(hour: Int, minute: Int) {
        guard Range.hours.contains(hour), Range.minutes.contains(minute) else { return nil }
        self.hour = hour
        self.minute = minute
    }

    /// 범위를 확인한 상수 시각. 코드에 적은 기본값에만 쓴다.
    static func fixed(hour: Int, minute: Int) -> ReminderTime {
        guard let time = ReminderTime(hour: hour, minute: minute) else {
            preconditionFailure("시·분 범위 밖의 상수: \(hour):\(minute)")
        }
        return time
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let hour = try container.decode(Int.self, forKey: .hour)
        let minute = try container.decode(Int.self, forKey: .minute)
        guard let time = ReminderTime(hour: hour, minute: minute) else {
            throw DecodingError.dataCorruptedError(
                forKey: .hour,
                in: container,
                debugDescription: Range.decodingFailure
            )
        }
        self = time
    }

    /// 하루의 시간 수.
    public static let hoursPerDay = Range.hours.count

    /// `hours` 시간 뒤의 같은 분. 자정을 넘으면 다음 날로 넘기지 않고 0시부터 센다.
    public func adding(hours: Int) -> ReminderTime {
        let hour = ((hour + hours) % Self.hoursPerDay + Self.hoursPerDay) % Self.hoursPerDay
        return .fixed(hour: hour, minute: minute)
    }

    public static func < (lhs: ReminderTime, rhs: ReminderTime) -> Bool {
        (lhs.hour, lhs.minute) < (rhs.hour, rhs.minute)
    }

    private enum CodingKeys: String, CodingKey {
        case hour
        case minute
    }
}

private enum Range {
    static let hours = 0 ... 23
    static let minutes = 0 ... 59
    static let decodingFailure = "시·분 범위 밖이다"
}
