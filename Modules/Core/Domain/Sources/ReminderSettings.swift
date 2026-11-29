//
//  ReminderSettings.swift
//  Domain
//

/// 기도 알림 설정. 처음에는 켜져 있고 기본 시각 3개를 쓴다.
///
/// 시각은 사용자가 더한 순서를 지킨다(편집 중에 행이 움직이지 않게). 같은 시각은 처음 것만 남고,
/// `maximumTimeCount` 개를 넘으면 뒤를 버린다. 저장값을 읽을 때도 같은 규칙을 적용한다.
public struct ReminderSettings: Hashable, Codable, Sendable {
    /// 하루에 둘 수 있는 알림 시각 수.
    public static let maximumTimeCount = 3
    /// 처음 설치했을 때의 시각(7:00, 12:30, 21:00).
    public static let defaultTimes: [ReminderTime] = [
        .fixed(hour: Preset.morningHour, minute: Preset.onTheHour),
        .fixed(hour: Preset.noonHour, minute: Preset.halfPast),
        .fixed(hour: Preset.eveningHour, minute: Preset.onTheHour),
    ]
    /// 시각을 더할 때 차례로 고르는 후보. 이미 있는 시각은 건너뛴다.
    public static let additionCandidates: [ReminderTime] = [
        .fixed(hour: Preset.earlyMorningHour, minute: Preset.onTheHour),
        .fixed(hour: Preset.afternoonHour, minute: Preset.onTheHour),
        .fixed(hour: Preset.nightHour, minute: Preset.onTheHour),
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

    /// 후보 가운데 아직 없는 첫 시각을 더한다. 꽉 찼거나 후보가 모두 있으면 바꾸지 않는다.
    public mutating func addNextTime() {
        guard canAddTime, let next = Self.additionCandidates.first(where: { !times.contains($0) }) else { return }
        times.append(next)
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            isEnabled: container.decode(Bool.self, forKey: .isEnabled),
            times: container.decode([ReminderTime].self, forKey: .times)
        )
    }

    private static func normalized(_ times: [ReminderTime]) -> [ReminderTime] {
        var seen = Set<ReminderTime>()
        return Array(times.filter { seen.insert($0).inserted }.prefix(maximumTimeCount))
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled
        case times
    }
}

/// 기본 시각과 더하기 후보의 시·분. 시안 `MyPrayer` 대지의 값이다.
private enum Preset {
    static let morningHour = 7
    static let noonHour = 12
    static let eveningHour = 21
    static let earlyMorningHour = 6
    static let afternoonHour = 15
    static let nightHour = 22
    static let onTheHour = 0
    static let halfPast = 30
}
