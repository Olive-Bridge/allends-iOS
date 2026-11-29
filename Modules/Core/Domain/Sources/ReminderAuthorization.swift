//
//  ReminderAuthorization.swift
//  Domain
//

/// 알림 권한 상태. 임시(provisional) 허용도 알림이 오므로 `authorized` 로 본다.
public enum ReminderAuthorization: Hashable, Sendable {
    /// 아직 묻지 않았다.
    case notDetermined
    /// 사용자가 거부했다. iOS 설정에서만 바꿀 수 있다.
    case denied
    case authorized
}
