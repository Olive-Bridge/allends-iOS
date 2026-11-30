//
//  TypographyTokens.swift
//  DesignSystem
//

import SwiftUI
import UIKit

// MARK: - 폰트 토큰

/// 하나의 텍스트 스타일을 서술하는 값 타입.
///
/// `textStyle`은 Dynamic Type 스케일링의 기준이 되며,
/// `lineHeight`는 디자인 시안의 행간(px)을 그대로 옮겨 적기 위한 값이다.
public struct FontToken: Hashable {
    public var size: CGFloat
    public var weight: Font.Weight
    /// Dynamic Type 스케일 기준. 접근성 설정에 따라 `size`가 이 스타일 비율로 확대된다.
    public var textStyle: Font.TextStyle
    /// 시안상의 행간(한 줄 높이). 글꼴 자체의 한 줄 높이보다 크면 그 차이만큼 줄 사이를 띄운다.
    public var lineHeight: CGFloat
    public var tracking: CGFloat = 0
    public var design: Font.Design = .default

    /// - Parameter lineHeightMultiple: 글자 크기 대비 행간 배수. 시안의 행간(px)이 아니라 비율로 받는다.
    public init(
        size: CGFloat,
        weight: Font.Weight,
        textStyle: Font.TextStyle,
        lineHeightMultiple: CGFloat = 1.4,
        tracking: CGFloat = 0,
        design: Font.Design = .default
    ) {
        self.size = size
        self.weight = weight
        self.textStyle = textStyle
        lineHeight = (size * lineHeightMultiple).rounded()
        self.tracking = tracking
        self.design = design
    }
}

// MARK: - 폰트 공급자

/// 실제 `Font` 인스턴스를 만드는 책임을 분리한다.
///
/// 시스템 폰트 → 커스텀 폰트 전환 시 토큰 정의는 그대로 두고
/// 구현체만 교체하면 된다.
public protocol FontProviding {
    func font(size: CGFloat, weight: Font.Weight, design: Font.Design) -> Font
    /// 이 글꼴이 줄 사이를 띄우지 않았을 때의 한 줄 높이. 토큰의 행간에서 이 값을 뺀 만큼만 줄 사이에 더한다.
    func naturalLineHeight(size: CGFloat, weight: Font.Weight, design: Font.Design) -> CGFloat
}

public extension FontProviding {
    /// 시스템 서체의 한 줄 높이. 시스템 서체를 쓰는 구현은 그대로 쓴다.
    func naturalLineHeight(size: CGFloat, weight: Font.Weight, design _: Font.Design) -> CGFloat {
        UIFont.systemFont(ofSize: size, weight: weight.uiFontWeight).lineHeight
    }
}

extension Font.Weight {
    /// `UIFont` 로 한 줄 높이를 잴 때 쓴다.
    var uiFontWeight: UIFont.Weight {
        switch self {
        case .ultraLight: .ultraLight
        case .thin: .thin
        case .light: .light
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        case .heavy: .heavy
        case .black: .black
        default: .regular
        }
    }
}

/// San Francisco 기본 구현.
public struct SystemFontProvider: FontProviding {
    public init() {}
    public func font(size: CGFloat, weight: Font.Weight, design: Font.Design) -> Font {
        .system(size: size, weight: weight, design: design)
    }
}

/// 커스텀 폰트 구현.
///
/// 굵기별 PostScript 이름을 클로저로 주입받아 하드코딩된 문자열이
/// 뷰 코드로 새어 나가지 않게 한다.
public struct CustomFontProvider: FontProviding {
    public init(
        postScriptName: @escaping (Font.Weight) -> String
    ) {
        self.postScriptName = postScriptName
    }

    /// 예: `{ weight in weight >= .semibold ? "Pretendard-SemiBold" : "Pretendard-Regular" }`
    public let postScriptName: (Font.Weight) -> String

    public func font(size: CGFloat, weight: Font.Weight, design _: Font.Design) -> Font {
        // 스케일링은 상위 ScaledMetric에서 이미 적용되므로 fixedSize로 생성한다.
        .custom(postScriptName(weight), fixedSize: size)
    }

    public func naturalLineHeight(size: CGFloat, weight: Font.Weight, design _: Font.Design) -> CGFloat {
        UIFont(name: postScriptName(weight), size: size)?.lineHeight
            ?? UIFont.systemFont(ofSize: size, weight: weight.uiFontWeight).lineHeight
    }
}

// MARK: - 타이포그래피 스케일

public struct TypographyTokens {
    public init(
        display: FontToken,
        eyebrow: FontToken,
        titleLarge: FontToken,
        titleMedium: FontToken,
        titleSmall: FontToken,
        bodyLarge: FontToken,
        bodyMedium: FontToken,
        bodyReading: FontToken,
        bodySmall: FontToken,
        label: FontToken,
        caption: FontToken,
        figureXLarge: FontToken,
        figureLarge: FontToken,
        figureMedium: FontToken,
        figureSmall: FontToken,
        footnote: FontToken,
        provider: any FontProviding
    ) {
        self.display = display
        self.eyebrow = eyebrow
        self.titleLarge = titleLarge
        self.titleMedium = titleMedium
        self.titleSmall = titleSmall
        self.bodyLarge = bodyLarge
        self.bodyMedium = bodyMedium
        self.bodyReading = bodyReading
        self.bodySmall = bodySmall
        self.label = label
        self.caption = caption
        self.figureXLarge = figureXLarge
        self.figureLarge = figureLarge
        self.figureMedium = figureMedium
        self.figureSmall = figureSmall
        self.footnote = footnote
        self.provider = provider
    }

    /// 탭 첫 화면의 큰 제목(세계 현황·나의 기도·설정).
    public var display: FontToken
    /// 탭 제목 바로 위의 작은 강조 줄(나라 수, 오늘 날짜, 앱 이름).
    public var eyebrow: FontToken
    public var titleLarge: FontToken
    public var titleMedium: FontToken
    public var titleSmall: FontToken
    public var bodyLarge: FontToken
    public var bodyMedium: FontToken
    /// bodyMedium 보다 한 단계 큰 본문(15). 오래 읽는 글(나라 상황)과 목록 칸의 주 글자(설정 칸 제목, 세계 탭 나라 이름).
    public var bodyReading: FontToken
    public var bodySmall: FontToken
    public var label: FontToken
    public var caption: FontToken

    /// 수치. 본문 서체(산세리프)를 굵게 쓴다. 연속 기록 일수, 비율, 인구처럼 한눈에 읽는 숫자에 쓴다.
    /// 연속 기록 일수처럼 카드의 주인공 수치(34).
    public var figureXLarge: FontToken
    /// 미전도 비율, 세계 현황, 기도한 날 같은 카드의 대표 수치(24).
    public var figureLarge: FontToken
    /// 시트 안 수치, 연속 기록이 없을 때의 안내처럼 한 단계 작은 수치(18).
    public var figureMedium: FontToken
    /// 정보 카드의 인구·주요 종교(16).
    public var figureSmall: FontToken
    /// 출처·안내처럼 가장 작은 글자(11).
    public var footnote: FontToken

    public var provider: any FontProviding
}

public extension TypographyTokens {
    /// 크기는 34·24·18·16·15·14·12·11 여덟 단계만 쓴다. 역할이 달라도 같은 단계를 나눠 써서
    /// 화면마다 크기가 조금씩 어긋나 보이지 않게 한다.
    static let standard = TypographyTokens(
        // 탭 제목(display)과 화면 안 제목(titleLarge·titleMedium)은 Noto Serif. AppFontProvider 가 .serif 를 바꿔 그린다.
        // 탭 제목 위 강조 줄(eyebrow)은 본문 서체(산세리프)다.
        display: FontToken(
            size: 24, weight: .bold, textStyle: .largeTitle, lineHeightMultiple: 1.25, tracking: -0.24, design: .serif
        ),
        eyebrow: FontToken(size: 14, weight: .semibold, textStyle: .subheadline, lineHeightMultiple: 1.3),
        titleLarge: FontToken(
            size: 24, weight: .bold, textStyle: .title, lineHeightMultiple: 1.3, tracking: -0.3, design: .serif
        ),
        titleMedium: FontToken(size: 18, weight: .bold, textStyle: .title2, lineHeightMultiple: 1.35, design: .serif),
        titleSmall: FontToken(size: 16, weight: .semibold, textStyle: .title3, lineHeightMultiple: 1.4),
        bodyLarge: FontToken(size: 16, weight: .regular, textStyle: .body, lineHeightMultiple: 1.5),
        bodyMedium: FontToken(size: 14, weight: .regular, textStyle: .callout, lineHeightMultiple: 1.5),
        bodyReading: FontToken(size: 15, weight: .regular, textStyle: .callout, lineHeightMultiple: 1.5),
        bodySmall: FontToken(size: 12, weight: .regular, textStyle: .subheadline, lineHeightMultiple: 1.45),
        label: FontToken(size: 14, weight: .semibold, textStyle: .headline, lineHeightMultiple: 1.2),
        caption: FontToken(size: 12, weight: .medium, textStyle: .caption, lineHeightMultiple: 1.3),
        figureXLarge: FontToken(size: 34, weight: .bold, textStyle: .largeTitle, lineHeightMultiple: 1.1),
        figureLarge: FontToken(size: 24, weight: .bold, textStyle: .title, lineHeightMultiple: 1.2),
        figureMedium: FontToken(size: 18, weight: .bold, textStyle: .title2, lineHeightMultiple: 1.2),
        figureSmall: FontToken(size: 16, weight: .bold, textStyle: .title3, lineHeightMultiple: 1.25),
        footnote: FontToken(size: 11, weight: .regular, textStyle: .caption2, lineHeightMultiple: 1.6),
        provider: AppFontProvider()
    )
}
