//
//  ReminderSchedulingError.swift
//  Domain
//

/// 기도 알림을 예약하지 못했다.
public enum ReminderSchedulingError: Error, Hashable, Sendable {
    /// 시스템이 예약을 거절했다(권한 없음, 한도 초과 등). `code` 는 시스템 오류 코드로, 원인을 가르려고 보고에 싣는다.
    case rejected(code: Int)
}
