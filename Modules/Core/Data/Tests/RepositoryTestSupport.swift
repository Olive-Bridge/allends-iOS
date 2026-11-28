//
//  RepositoryTestSupport.swift
//  DataTests
//

import Domain
import Foundation
import Networking
import OpenAPIRuntime
import Testing

/// Repository 테스트가 함께 쓰는 값과 응답 생성기.
enum RepositoryTestSupport {
    /// 테스트의 "오늘"(2026-11-28). 저장본의 `savedOn` 이 된다.
    static func today() throws -> LocalDate {
        try date("2026-11-28")
    }

    static func date(_ string: String) throws -> LocalDate {
        try #require(LocalDate(string: string))
    }

    /// 서버 에러 응답 본문.
    static func errorBody(code: String) -> Components.Responses._Error {
        .init(body: .json(.init(error: .init(code: code, message: ""))))
    }

    /// 런타임이 호출부에 던지는 형태로 감싼다.
    static func clientError(_ underlying: any Error, operationID: String) -> ClientError {
        ClientError(
            operationID: operationID,
            operationInput: operationID,
            causeDescription: "Transport threw an error.",
            underlyingError: underlying
        )
    }
}
