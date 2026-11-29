//
//  AppearanceMode.swift
//  Domain
//

/// 화면 모드. `system` 은 기기 설정을 따른다.
///
/// 원시값은 기기에 저장하는 값이다. 바꾸면 저장된 선택을 읽지 못한다.
public enum AppearanceMode: String, CaseIterable, Codable, Hashable, Sendable {
    case system
    case light
    case dark
}
