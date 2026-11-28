//
//  FlexibleISO8601DateTranscoderTests.swift
//  NetworkingTests
//

import Foundation
@testable import Networking
import Testing

@Suite("FlexibleISO8601DateTranscoder")
struct FlexibleISO8601DateTranscoderTests {
    private let transcoder = FlexibleISO8601DateTranscoder()
    /// 2026-11-27T17:27:36Z
    private static let wholeSeconds: TimeInterval = 1_795_800_456

    @Test("서버의 마이크로초 형식을 읽는다")
    func decode_microseconds_parses() throws {
        let date = try transcoder.decode("2026-11-27T17:27:36.476271Z")

        #expect(abs(date.timeIntervalSince1970 - (Self.wholeSeconds + 0.476271)) < 0.001)
    }

    @Test("밀리초 형식을 읽는다")
    func decode_milliseconds_parses() throws {
        let date = try transcoder.decode("2026-11-27T17:27:36.500Z")

        #expect(abs(date.timeIntervalSince1970 - (Self.wholeSeconds + 0.5)) < 0.001)
    }

    @Test("소수 초가 없는 형식을 읽는다")
    func decode_wholeSeconds_parses() throws {
        #expect(try transcoder.decode("2026-11-27T17:27:36Z").timeIntervalSince1970 == Self.wholeSeconds)
    }

    @Test("시간대 오프셋 형식을 읽는다")
    func decode_offset_parses() throws {
        #expect(try transcoder.decode("2026-11-28T02:27:36+09:00").timeIntervalSince1970 == Self.wholeSeconds)
    }

    @Test("ISO 8601 이 아니면 던진다", arguments: ["2026-11-27", "2026/11/27 17:27:36", ""])
    func decode_invalid_throws(string: String) {
        #expect(throws: (any Error).self) {
            try transcoder.decode(string)
        }
    }
}
