//
//  UpdatePolicyTests.swift
//  DomainTests
//

import Domain
import Foundation
import Testing

@Suite("UpdatePolicy.requirement")
struct UpdatePolicyTests {
    @Test("버전에 따라 강제·권장·없음", arguments: [
        ("1.0.9", UpdateRequirement.required),
        ("1.1.0", .recommended),
        ("1.1.5", .recommended),
        ("1.2.0", .none),
        ("1.3", .none),
    ])
    func requirement_byVersion(current: String, expected: UpdateRequirement) throws {
        let policy = try UpdatePolicy(
            minimumVersion: #require(AppVersion(string: "1.1.0")),
            latestVersion: #require(AppVersion(string: "1.2.0")),
            storeURL: #require(URL(string: "https://apps.apple.com/app/id0"))
        )

        #expect(try policy.requirement(for: #require(AppVersion(string: current))) == expected)
    }
}
