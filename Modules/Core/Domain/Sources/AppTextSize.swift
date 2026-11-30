//
//  AppTextSize.swift
//  Domain
//

/// 앱 글자 크기. `system` 은 기기의 글자 크기 설정(접근성 크기 포함)을 따른다.
///
/// 나머지는 앱 안에서만 쓰는 크기로, 일반 단계까지만 고를 수 있다.
/// 원시값은 기기에 저장하는 값이다. 바꾸면 저장된 선택을 읽지 못한다.
public enum AppTextSize: String, CaseIterable, Codable, Hashable, Sendable {
    case system
    case small
    case standard
    case large
}
