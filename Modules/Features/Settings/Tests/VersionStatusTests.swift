//
//  VersionStatusTests.swift
//  SettingsTests
//

import Domain
import Foundation
@testable import Settings
import Testing

@Suite("VersionStatus")
struct VersionStatusTests {
    @Test("설치 버전이 최신보다 낮으면 업데이트다")
    func make_olderThanLatest_updateAvailable() throws {
        let config = try Self.config(latest: "1.2.0")

        let status = VersionStatus.make(installed: "1.1.9", config: config)

        #expect(status == .updateAvailable(current: "1.1.9", latest: "1.2.0", storeURL: Self.storeURL))
    }

    @Test("최신 버전은 세 자리로 보인다", arguments: [("2", "2.0.0"), ("1.10", "1.10.0"), ("1.2.3.4", "1.2.3.4")])
    func make_latestVersion_displaysAtLeastThreeComponents(latest: String, expected: String) throws {
        let config = try Self.config(latest: latest)

        let status = VersionStatus.make(installed: "1.0.0", config: config)

        #expect(status == .updateAvailable(current: "1.0.0", latest: expected, storeURL: Self.storeURL))
    }

    @Test("설치 버전이 최신과 같거나 높으면 최신 버전이다", arguments: ["1.2.0", "1.2", "1.3.0"])
    func make_sameOrNewer_upToDate(installed: String) throws {
        let config = try Self.config(latest: "1.2.0")

        let status = VersionStatus.make(installed: installed, config: config)

        #expect(status == .upToDate(current: installed))
    }

    @Test("설정이 없으면 현재 버전만 보인다")
    func make_noConfig_unknown() {
        #expect(VersionStatus.make(installed: "1.0.0", config: nil) == .unknown(current: "1.0.0"))
    }

    @Test("업데이트 정책이 없으면 현재 버전만 보인다")
    func make_noPolicy_unknown() {
        let config = AppConfig(update: nil, notices: [])

        #expect(VersionStatus.make(installed: "1.0.0", config: config) == .unknown(current: "1.0.0"))
    }

    @Test("설치 버전을 해석하지 못하면 현재 버전만 보인다")
    func make_unparsableInstalled_unknown() throws {
        let config = try Self.config(latest: "1.2.0")

        #expect(VersionStatus.make(installed: "", config: config) == .unknown(current: ""))
    }

    private static let storeURL = URL(filePath: "/store")

    private static func config(latest: String) throws -> AppConfig {
        let minimum = try #require(AppVersion(string: "1.0.0"))
        let latest = try #require(AppVersion(string: latest))
        return AppConfig(
            update: UpdatePolicy(minimumVersion: minimum, latestVersion: latest, storeURL: storeURL),
            notices: []
        )
    }
}
