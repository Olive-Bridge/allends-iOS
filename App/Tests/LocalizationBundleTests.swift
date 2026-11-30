//
//  LocalizationBundleTests.swift
//  AllEndsTests
//

import DesignSystem
import Domain
import Foundation
import Testing

/// 앱과 모듈의 문자열 번들이 지원 언어를 모두 싣는지 본다.
///
/// 문자열 카탈로그의 원문은 한국어지만 개발 지역은 영어다(지원하지 않는 언어는 영어로 떨어진다).
/// 카탈로그에 `ko` 항목이 하나도 없으면 빌드가 `ko.lproj` 를 만들지 않고, 한국어 기기도 영어로 떨어진다.
@Suite("LocalizationBundle")
struct LocalizationBundleTests {
    @Test("문구가 있는 모든 번들이 지원 언어를 모두 싣는다")
    func bundles_문구있음_지원언어모두() throws {
        let supported = try #require(Bundle.main.object(forInfoDictionaryKey: InfoKey.localizations) as? [String])
        let bundles = Self.stringBundles()

        #expect(bundles.count >= Self.minimumStringBundles)
        for bundle in bundles {
            let missing = Set(supported).subtracting(bundle.localizations)
            #expect(missing.isEmpty, "\(bundle.bundleURL.lastPathComponent) 에 \(missing.sorted()) 가 없다")
        }
    }

    @Test("한국어를 고르면 번들마다 한국어 문구를 쓴다")
    func preferredLocalizations_한국어_한국어() {
        for bundle in Self.stringBundles() {
            let preferred = Bundle.preferredLocalizations(from: bundle.localizations, forPreferences: ["ko-KR"])
            #expect(preferred.first == "ko", "\(bundle.bundleURL.lastPathComponent)")
        }
    }

    @Test(
        "앱 안에서 고르는 언어마다 번들마다 그 언어의 하위 번들을 찾는다",
        arguments: AppLanguage.allCases
    )
    func appLocalization_언어마다_하위번들(language: AppLanguage) {
        // 언어 코드와 빌드된 `.lproj` 이름이 어긋나면 기본 번들로 조용히 떨어져, 고른 언어가 바로 적용되지 않는다.
        for bundle in Self.stringBundles() {
            let resolved = AppLocalization.bundle(for: bundle, languageCode: language.rawValue)
            #expect(
                resolved.bundleURL.lastPathComponent == "\(language.rawValue).\(Table.projectType)",
                "\(bundle.bundleURL.lastPathComponent) 에서 \(language.rawValue) 를 찾지 못했다"
            )
        }
    }

    /// 앱 번들과 그 안의 리소스 번들 가운데 `Localizable` 표가 있는 것.
    private static func stringBundles() -> [Bundle] {
        let resources = Bundle.main.urls(forResourcesWithExtension: "bundle", subdirectory: nil) ?? []
        let candidates = [Bundle.main] + resources.compactMap(Bundle.init(url:))
        return candidates.filter { bundle in
            bundle.localizations.contains { localization in
                let url = bundle.url(
                    forResource: Table.name,
                    withExtension: Table.type,
                    subdirectory: nil,
                    localization: localization
                )
                return url != nil
            }
        }
    }

    /// 앱 + 문구가 있는 모듈 6개(CountryProfile·DesignSystem·MyPrayer·Settings·Today·World).
    private static let minimumStringBundles = 7

    private enum Table {
        static let name = "Localizable"
        static let type = "strings"
        static let projectType = "lproj"
    }

    private enum InfoKey {
        static let localizations = "CFBundleLocalizations"
    }
}
