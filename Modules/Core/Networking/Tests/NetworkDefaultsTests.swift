//
//  NetworkDefaultsTests.swift
//  NetworkingTests
//

@testable import Networking
import Testing

@Suite("NetworkDefaults 세션 설정")
struct NetworkDefaultsTests {
    @Test("API 세션의 URLCache 는 디스크에 쓰지 않는다")
    func makeSessionConfiguration_urlCache_hasNoDiskCapacity() throws {
        let cache = try #require(NetworkDefaults.makeSessionConfiguration().urlCache)

        #expect(cache.diskCapacity == 0)
    }
}
