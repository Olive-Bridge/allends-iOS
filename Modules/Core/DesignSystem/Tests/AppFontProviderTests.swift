//
//  AppFontProviderTests.swift
//  DesignSystemTests
//

@testable import DesignSystem
import Testing
import UIKit

@Suite("제목 서체")
@MainActor
struct AppFontProviderTests {
    /// 파일 이름이나 PostScript 이름이 어긋나면 제목이 조용히 시스템 서체로 바뀐다. 그 회귀를 막는다.
    @Test("모든 문자 체계의 서체가 번들에서 등록된다", arguments: SerifScript.allCases)
    func init_registersBundledFont(script: SerifScript) {
        _ = AppFontProvider(serifScript: script)

        #expect(UIFont(name: script.postScriptName, size: FontSize.sample) != nil)
    }

    @Test("한국어 서체에 앱의 대표 제목 글자가 들어 있다")
    func koreanFont_containsTitleCharacters() throws {
        _ = AppFontProvider(serifScript: .korean)
        let font = try #require(UIFont(name: SerifScript.korean.postScriptName, size: FontSize.sample))
        let characters = Array(SampleText.koreanTitle.utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)

        let allFound = CTFontGetGlyphsForCharacters(font, characters, &glyphs, characters.count)

        #expect(allFound)
    }

    private enum FontSize {
        static let sample: CGFloat = 20
    }

    private enum SampleText {
        /// 국가 이름(Locale)에서 온 글자. 서체를 다시 만들 때 빠지면 실패한다.
        static let koreanTitle = "대한민국미얀마"
    }
}
