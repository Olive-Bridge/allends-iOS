//
//  ReminderSettings.swift
//  Domain
//

/// 기도 알림 설정. 처음에는 켜져 있고 기본 시각 3개를 쓴다.
///
/// 시각은 이른 순서로 둔다. 같은 시각은 하나만 남고, `maximumTimeCount` 개를 넘으면 늦은 시각을 버린다.
/// 저장값을 읽을 때도 같은 규칙을 적용한다.
public struct ReminderSettings: Hashable, Codable, Sendable {
    /// 하루에 둘 수 있는 알림 시각 수.
    public static let maximumTimeCount = 3
    /// 처음 설치했을 때의 시각(9:00, 12:00, 21:00).
    public static let defaultTimes: [ReminderTime] = [
        .fixed(hour: Preset.morningHour, minute: Preset.onTheHour),
        .fixed(hour: Preset.noonHour, minute: Preset.onTheHour),
        .fixed(hour: Preset.eveningHour, minute: Preset.onTheHour),
    ]
    /// 처음 설치했을 때의 설정.
    public static let `default` = ReminderSettings(isEnabled: true, times: defaultTimes)

    public var isEnabled: Bool
    /// 중복이 없고 `maximumTimeCount` 개 이하다.
    public private(set) var times: [ReminderTime]

    public init(isEnabled: Bool, times: [ReminderTime]) {
        self.isEnabled = isEnabled
        self.times = Self.normalized(times)
    }

    /// 시각을 더 둘 수 있는지.
    public var canAddTime: Bool {
        times.count < Self.maximumTimeCount
    }

    /// 시각 목록을 바꾼다. 중복과 넘치는 시각은 버린다.
    public mutating func setTimes(_ times: [ReminderTime]) {
        self.times = Self.normalized(times)
    }

    /// `preferred`(보통 지금 시각)를 더한다. 이미 있으면 1시간씩 뒤로 미뤄 처음 비는 시각을 더한다.
    /// 꽉 찼으면 바꾸지 않는다. 더한 뒤에는 이른 순서로 다시 놓인다.
    public mutating func addTime(preferring preferred: ReminderTime) {
        guard canAddTime else { return }
        let free = (0 ..< ReminderTime.hoursPerDay)
            .lazy
            .map { preferred.adding(hours: $0) }
            .first { !times.contains($0) }
        guard let free else { return }
        times = Self.normalized(times + [free])
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            isEnabled: container.decode(Bool.self, forKey: .isEnabled),
            times: container.decode([ReminderTime].self, forKey: .times)
        )
    }

    private static func normalized(_ times: [ReminderTime]) -> [ReminderTime] {
        Array(Set(times).sorted().prefix(maximumTimeCount))
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled
        case times
    }
}

/// 기본 시각의 시·분. 오전 9시·낮 12시·오후 9시다(시안의 7:00·12:30·21:00 에서 바꿨다).
private enum Preset {
    static let morningHour = 9
    static let noonHour = 12
    static let eveningHour = 21
    static let onTheHour = 0
}
