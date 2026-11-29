//
//  ReminderRequest.swift
//  Domain
//

/// 한 번 울릴 기도 알림. 기기 현지 날짜와 시각에 울린다.
public struct ReminderRequest: Hashable, Sendable {
    /// 예약 식별자의 접두사. 이 접두사로 시작하는 예약만 기도 알림이다.
    public static let identifierPrefix = "reminder."

    public let date: LocalDate
    public let time: ReminderTime

    public init(date: LocalDate, time: ReminderTime) {
        self.date = date
        self.time = time
    }

    /// `reminder.<yyyy-MM-dd>.<HHmm>`. 같은 날짜·시각이면 같은 값이라 다시 등록하면 바뀐다.
    public var identifier: String {
        Self.identifierPrefix + date.string + Format.separator + String(format: Format.time, time.hour, time.minute)
    }
}

private enum Format {
    static let separator = "."
    static let time = "%02d%02d"
}
