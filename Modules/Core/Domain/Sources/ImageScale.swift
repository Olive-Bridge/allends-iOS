//
//  ImageScale.swift
//  Domain
//

/// 이미지 배율. 서버 키(`"2x"`, `"3x"`)와 원시값이 같다.
public enum ImageScale: String, CaseIterable, Hashable, Sendable {
    case x2 = "2x"
    case x3 = "3x"
}
