//
//  ServerErrorCodeTests.swift
//  DataTests
//

@testable import Data
import Networking
import Testing

@Suite("서버 에러 코드 해석")
struct ServerErrorCodeTests {
    @Test("아는 코드는 해당 case 가 된다")
    func init_knownCode_returnsCase() {
        let response = Self.errorResponse(code: "DATE_OUT_OF_RANGE")

        #expect(ServerErrorCode(response) == .dateOutOfRange)
    }

    @Test("모르는 코드는 nil 이다")
    func init_unknownCode_returnsNil() {
        let response = Self.errorResponse(code: "SOMETHING_NEW")

        #expect(ServerErrorCode(response) == nil)
    }

    private static func errorResponse(code: String) -> Components.Responses._Error {
        .init(body: .json(.init(error: .init(code: code, message: ""))))
    }
}
