//
//  WebLinkPolicyTests.swift
//  SettingsTests
//

import Foundation
@testable import Settings
import Testing

@Suite("WebLinkPolicy")
struct WebLinkPolicyTests {
    private let host = "olivebridge.net"

    @Test("같은 호스트의 https 주소는 안에서 연다", arguments: [
        "https://olivebridge.net/allends/privacy",
        "https://olivebridge.net/allends/privacy?lang=en",
        "https://OliveBridge.NET/allends/support",
    ])
    func sameHost_allows(address: String) throws {
        let url = try #require(URL(string: address))

        #expect(WebLinkPolicy.decision(for: url, allowedHost: host) == .allow)
    }

    @Test("다른 호스트나 https 가 아닌 스킴은 바깥으로 넘긴다", arguments: [
        "https://policies.google.com/privacy",
        "mailto:olivebridge@example.com",
        "ftp://olivebridge.net/allends/privacy",
        // ATS 가 막아 안에서 열면 오류 화면만 뜬다.
        "http://olivebridge.net/allends/privacy",
    ])
    func otherLinks_openExternally(address: String) throws {
        let url = try #require(URL(string: address))

        #expect(WebLinkPolicy.decision(for: url, allowedHost: host) == .openExternally)
    }
}
