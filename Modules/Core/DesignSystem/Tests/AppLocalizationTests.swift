//
//  AppLocalizationTests.swift
//  DesignSystemTests
//

@testable import DesignSystem
import Foundation
import Testing

/// 언어 코드로 하위 번들을 고르는 규칙. 지금 언어(전역)는 바꾸지 않는다. 바꾸면 함께 도는 스냅샷이 다른 언어로 그려진다.
@Suite("AppLocalization")
struct AppLocalizationTests {
    /// DesignSystem 의 문구 번들. 테스트 타깃에도 자기 리소스가 있어 여기서 `.module` 은 테스트 번들을 가리킨다.
    /// 이 프로세스에서는 지금 언어를 정하지 않으므로 `localizedModule` 은 DesignSystem 의 `.module` 그대로다.
    private let strings = Bundle.localizedModule

    @Test("언어를 정하지 않았으면 기본 번들을 그대로 쓴다")
    func bundle_noCode_returnsBase() {
        #expect(AppLocalization.bundle(for: strings, languageCode: nil) === strings)
    }

    @Test("그 언어의 문구가 없으면 기본 번들로 대신한다")
    func bundle_unknownCode_returnsBase() {
        #expect(AppLocalization.bundle(for: strings, languageCode: "xx") === strings)
    }

    @Test("그 언어의 문구가 있으면 하위 번들에서 찾는다")
    func bundle_supportedCode_returnsLproj() {
        let resolved = AppLocalization.bundle(for: strings, languageCode: "fr")

        #expect(resolved.bundleURL.lastPathComponent == "fr.lproj")
        #expect(String(localized: "확인", bundle: resolved) != "확인")
    }
}
