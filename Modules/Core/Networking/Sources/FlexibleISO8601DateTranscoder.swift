//
//  FlexibleISO8601DateTranscoder.swift
//  Networking
//

import Foundation
import OpenAPIRuntime

/// 소수 초가 있어도 없어도 읽는 ISO 8601 `DateTranscoder`.
///
/// 서버(FastAPI/Pydantic)는 `date-time` 에 마이크로초를 붙이고(`2026-11-27T17:27:36.476271Z`), 소수 초가 0 이면 붙이지 않는다.
/// 런타임 기본값(`ISO8601DateTranscoder`)은 소수 초를 읽지 못해 응답 전체의 디코딩이 실패한다.
/// 보내는 쪽(쿼리·본문의 날짜)은 소수 초 없이 쓴다. 지금 명세에 날짜를 보내는 요청은 없다.
struct FlexibleISO8601DateTranscoder: DateTranscoder {
    func encode(_ date: Date) throws -> String {
        date.formatted(Style.whole)
    }

    func decode(_ string: String) throws -> Date {
        if let date = try? Style.fractional.parse(string) {
            return date
        }
        // 소수 초 형식이 아니면 소수 초 없는 형식으로 다시 읽는다. 둘 다 아니면 그 에러를 던진다.
        return try Style.whole.parse(string)
    }
}

private enum Style {
    static let fractional = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    static let whole = Date.ISO8601FormatStyle()
}
