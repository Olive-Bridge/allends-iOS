//
//  AppVersionTests.swift
//  DomainTests
//

import Domain
import Testing

@Suite("AppVersion")
struct AppVersionTests {
    @Test("자리마다 정수로 비교한다(문자열 비교가 아니다)")
    func compare_numericPerComponent() throws {
        let lower = try #require(AppVersion(string: "1.9.0"))
        let higher = try #require(AppVersion(string: "1.10.0"))

        #expect(lower < higher)
    }

    @Test("빠진 자리는 0 이라 자릿수가 달라도 같은 버전이다")
    func equal_missingComponentsAreZero() {
        #expect(AppVersion(string: "1.2") == AppVersion(string: "1.2.0"))
    }

    @Test("자릿수가 다르면 빠진 자리를 0 으로 비교한다")
    func compare_differentLengths() throws {
        let shorter = try #require(AppVersion(string: "1.2"))
        let longer = try #require(AppVersion(string: "1.2.1"))

        #expect(shorter < longer)
    }

    @Test("숫자와 점 밖의 형식은 nil", arguments: ["", "1..2", "1.2-beta", "v1.2", "1.2.", " 1.2", "١.٢"])
    func init_invalid_returnsNil(string: String) {
        #expect(AppVersion(string: string) == nil)
    }
}
