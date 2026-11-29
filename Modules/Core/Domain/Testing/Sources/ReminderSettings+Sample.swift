//
//  ReminderSettings+Sample.swift
//  DomainTesting
//

import Domain

public extension ReminderSettings {
    /// 켜져 있고 시각이 꽉 찬(7:00, 12:30, 21:00) 설정. 테스트가 제품 기본값(`default`)이 바뀌어도 흔들리지 않게 쓴다.
    static let sampleFull = ReminderSettings(isEnabled: true, times: sampleTimes)

    /// `sampleFull` 의 시각.
    static let sampleTimes: [ReminderTime] = [
        sampleTime(hour: SampleTime.morningHour, minute: 0),
        sampleTime(hour: SampleTime.noonHour, minute: SampleTime.halfPast),
        sampleTime(hour: SampleTime.eveningHour, minute: 0),
    ]

    private static func sampleTime(hour: Int, minute: Int) -> ReminderTime {
        guard let time = ReminderTime(hour: hour, minute: minute) else {
            preconditionFailure("샘플 시각은 범위 안이다: \(hour):\(minute)")
        }
        return time
    }
}

private enum SampleTime {
    static let morningHour = 7
    static let noonHour = 12
    static let eveningHour = 21
    static let halfPast = 30
}
