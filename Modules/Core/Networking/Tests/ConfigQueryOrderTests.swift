//
//  ConfigQueryOrderTests.swift
//  NetworkingTests
//

import Foundation
import HTTPTypes
import Networking
import OpenAPIRuntime
import os
import Testing

/// 서버 캐시 주소 규칙(기획서)은 `/v1/config?platform=…&lang=…` 순서를 전제한다.
/// 생성 클라이언트가 만드는 쿼리 순서를 고정한다. 바뀌면 서버 캐시 규칙과 함께 봐야 한다.
@Suite("getConfig 쿼리 순서")
struct ConfigQueryOrderTests {
    @Test("쿼리는 platform 다음 lang 이다")
    func getConfig_queryOrder_isPlatformThenLang() async throws {
        let transport = RecordingTransport()
        let serverURL = try #require(URL(string: "https://api.example.com"))
        let client = Client(serverURL: serverURL, transport: transport)

        _ = try? await client.getConfig(query: .init(platform: .ios, lang: .zhHans))

        #expect(transport.paths == ["/v1/config?platform=ios&lang=zh-Hans"])
    }
}

/// 요청 경로를 기록하고 실패하는 전송. 응답은 이 테스트가 보지 않는다.
private final class RecordingTransport: ClientTransport {
    private let storage = OSAllocatedUnfairLock<[String]>(initialState: [])

    var paths: [String] {
        storage.withLock { $0 }
    }

    func send(
        _ request: HTTPRequest,
        body _: HTTPBody?,
        baseURL _: URL,
        operationID _: String
    ) async throws -> (HTTPResponse, HTTPBody?) {
        storage.withLock { $0.append(request.path ?? "") }
        throw RecordedOnly()
    }
}

private struct RecordedOnly: Error {}
