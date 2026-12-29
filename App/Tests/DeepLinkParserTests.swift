//
//  DeepLinkParserTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Domain
import Foundation
import Testing

@Suite("DeepLinkParser")
struct DeepLinkParserTests {
    private let parser = DeepLinkParser()
    private let detailLink = DeepLink(tab: .world, path: [.world(.country(iso2: "KR"))])

    @Test("커스텀 스킴 상세 URL 은 World 탭의 상세 스택이 된다")
    func parse_customSchemeDetail_returnsCountryDetail() throws {
        let url = try #require(URL(string: "allends://world/countries/KR"))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("웹 URL 도 스킴과 무관하게 같은 결과가 된다")
    func parse_webURLDetail_returnsCountryDetail() throws {
        let url = try #require(URL(string: "https://allends.olivebridge.net/world/countries/KR"))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("탭 세그먼트만 있으면 탭 루트가 된다")
    func parse_tabOnly_returnsEmptyPath() throws {
        let url = try #require(URL(string: "allends://world"))

        #expect(parser.parse(url) == DeepLink(tab: .world, path: []))
    }

    @Test("알 수 없는 탭이면 nil 이다")
    func parse_unknownTab_returnsNil() throws {
        let url = try #require(URL(string: "allends://nope"))

        #expect(parser.parse(url) == nil)
    }

    @Test("탭은 맞지만 하위 경로를 해석할 수 없으면 nil 이다")
    func parse_invalidSubpath_returnsNil() throws {
        let url = try #require(URL(string: "allends://world/unknown/1"))

        #expect(parser.parse(url) == nil)
    }

    @Test("쿼리와 프래그먼트는 무시한다")
    func parse_queryAndFragment_ignored() throws {
        let url = try #require(URL(string: "allends://world/countries/KR?source=push#top"))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("host 가 빈 커스텀 스킴은 경로만으로 해석한다")
    func parse_customSchemeWithoutHost_usesPath() throws {
        let url = try #require(URL(string: "allends:///world/countries/KR"))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("대문자 웹 스킴도 웹 URL 로 판정한다")
    func parse_uppercaseWebScheme_returnsCountryDetail() throws {
        let url = try #require(URL(string: "HTTPS://allends.olivebridge.net/world/countries/KR"))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("탭 세그먼트는 대소문자를 무시한다")
    func parse_uppercaseTabSegment_returnsCountryDetail() throws {
        let url = try #require(URL(string: "allends://World/countries/KR"))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("탭 뒤의 세그먼트는 피처가 해석한다(소문자 나라 코드는 대문자가 된다)")
    func parse_lowercaseCountryCode_isNormalizedByFeature() throws {
        let url = try #require(URL(string: "allends://world/countries/kr"))

        #expect(parser.parse(url) == DeepLink(tab: .world, path: [.world(.country(iso2: "KR"))]))
    }

    @Test("하위 화면이 없는 탭은 탭 세그먼트만 받는다", arguments: [
        ("today", AppTab.today),
        ("my-prayer", AppTab.myPrayer),
        ("settings", AppTab.settings),
    ])
    func parse_rootOnlyTab_returnsTabRoot(segment: String, tab: AppTab) throws {
        let url = try #require(URL(string: "allends://\(segment)"))

        #expect(parser.parse(url) == DeepLink(tab: tab, path: []))
    }

    @Test("하위 화면이 없는 탭에 하위 경로가 붙으면 nil 이다")
    func parse_rootOnlyTabWithSubpath_returnsNil() throws {
        let url = try #require(URL(string: "allends://settings/anything"))

        #expect(parser.parse(url) == nil)
    }

    @Test("세그먼트가 없으면 nil 이다")
    func parse_noSegments_returnsNil() throws {
        let url = try #require(URL(string: "https://allends.olivebridge.net"))

        #expect(parser.parse(url) == nil)
    }

    @Test("공유 버튼이 만드는 주소는 언어와 상관없이 그 나라 상세가 된다", arguments: AppLanguage.allCases)
    func parse_shareLink_returnsCountryDetail(language: AppLanguage) throws {
        let url = try #require(CountryShareLink.url(iso2: "KR", language: language))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("공유 주소의 소문자 코드·끝의 슬래시·대문자 도메인·쿼리의 특수 문자도 같은 나라 상세가 된다", arguments: [
        "https://allends.olivebridge.net/world/countries/kr?lang=ko",
        "https://allends.olivebridge.net/world/countries/KR/?lang=ko",
        "https://allends.olivebridge.net/world/countries/kr/",
        "https://ALLENDS.olivebridge.net/world/countries/KR?lang=zh-Hant",
        "https://allends.olivebridge.net/world/countries/KR?lang=ko&src=a|b",
    ])
    func parse_shareLinkVariants_returnsCountryDetail(address: String) throws {
        let url = try #require(URL(string: address))

        #expect(parser.parse(url) == detailLink)
    }

    @Test("다른 도메인의 웹 URL 은 경로가 같아도 nil 이다", arguments: [
        "https://example.com/world/countries/KR",
        "https://olivebridge.net/world/countries/KR",
        "https://allends.olivebridge.net.example.com/world/countries/KR",
        "https:///world/countries/KR",
    ])
    func parse_otherHost_returnsNil(address: String) throws {
        let url = try #require(URL(string: address))

        #expect(parser.parse(url) == nil)
    }
}
