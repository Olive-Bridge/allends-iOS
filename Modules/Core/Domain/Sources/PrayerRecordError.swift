//
//  PrayerRecordError.swift
//  Domain
//

/// 기도 기록을 저장하지 못한 이유.
public enum PrayerRecordError: Error, Equatable, Sendable {
    /// 저장된 기록을 읽지 못했다. 덮어쓰면 기록이 사라지므로 쓰기를 거절했다.
    case recordsUnreadable
    /// 기기에 쓰지 못했다.
    case saveFailed
}
