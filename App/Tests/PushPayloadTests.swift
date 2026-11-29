//
//  PushPayloadTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Foundation
import Testing
import WorldInterface

/// 테스트 번들(URL 스킴이 없다)을 찾는 표식.
private final class BundleMarker {}

@Suite("PushPayload")
struct PushPayloadTests {
    private let emergency: [AnyHashable: Any] = ["type": "emergency", "iso2": "KR", "date": "2026-11-29"]

    @Test("긴급 지정이면 그 나라의 국가 상세 링크를 돌려준다")
    func destination_emergency_returnsCountryLink() {
        #expect(PushPayload.destination(from: emergency) == URL(string: "allends://world/countries/KR"))
    }

    @Test("돌려준 링크는 딥링크 파서가 국가 상세로 읽는다")
    func destination_emergency_parsesToCountryDetail() throws {
        let url = try #require(PushPayload.destination(from: emergency))

        #expect(DeepLinkParser().parse(url) == DeepLink(tab: .world, path: [.world(.country(iso2: "KR"))]))
    }

    @Test("스킴은 앱 Info.plist 의 URL 스킴을 쓴다")
    func urlScheme_readsInfoPlist() {
        #expect(PushPayload.urlScheme(in: .main) == "allends")
    }

    @Test("URL 스킴이 없는 번들에서는 링크를 만들지 않는다")
    func destination_bundleWithoutScheme_returnsNil() {
        #expect(PushPayload.destination(from: emergency, bundle: Bundle(for: BundleMarker.self)) == nil)
    }

    @Test("date 가 없어도 연다")
    func destination_missingDate_stillOpens() {
        let userInfo: [AnyHashable: Any] = ["type": "emergency", "iso2": "MM"]

        #expect(PushPayload.destination(from: userInfo) == URL(string: "allends://world/countries/MM"))
    }

    @Test("type 이 emergency 가 아니면 nil 이다")
    func destination_otherType_returnsNil() {
        let userInfo: [AnyHashable: Any] = ["type": "notice", "iso2": "KR"]

        #expect(PushPayload.destination(from: userInfo) == nil)
    }

    @Test("type 이 없으면 nil 이다")
    func destination_missingType_returnsNil() {
        let userInfo: [AnyHashable: Any] = ["iso2": "KR"]

        #expect(PushPayload.destination(from: userInfo) == nil)
    }

    @Test("iso2 가 없으면 nil 이다")
    func destination_missingISO2_returnsNil() {
        let userInfo: [AnyHashable: Any] = ["type": "emergency"]

        #expect(PushPayload.destination(from: userInfo) == nil)
    }

    @Test("iso2 가 대문자 두 글자가 아니면 nil 이다", arguments: ["kr", "KOR", "K", "", "K1", "가나"])
    func destination_invalidISO2_returnsNil(iso2: String) {
        let userInfo: [AnyHashable: Any] = ["type": "emergency", "iso2": iso2]

        #expect(PushPayload.destination(from: userInfo) == nil)
    }

    @Test("iso2 가 문자열이 아니면 nil 이다")
    func destination_iso2NotString_returnsNil() {
        let userInfo: [AnyHashable: Any] = ["type": "emergency", "iso2": 42]

        #expect(PushPayload.destination(from: userInfo) == nil)
    }
}
