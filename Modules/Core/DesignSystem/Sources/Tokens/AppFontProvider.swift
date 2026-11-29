//
//  AppFontProvider.swift
//  DesignSystem
//

import SwiftUI
import UIKit

/// AllEnds 의 서체 규칙(기획서 "디자인"): 제목은 Noto Serif, 본문은 시스템 서체.
///
/// `FontToken.design` 이 `.serif` 인 토큰만 Noto Serif 로 그린다. 앱에 넣은 파일은 Bold 하나뿐이라
/// 세리프 토큰은 굵기와 관계없이 Bold 로 그린다. 나머지는 시스템 서체라 Dynamic Type 과 언어별 서체를 그대로 따른다.
///
/// 서체 파일에는 앱에서 쓰는 글자만 들어 있다(`Scripts/font-subset.sh`). 없는 글자는 굵은 시스템 서체로 대신 그린다.
/// 서버에서 오는 문구(공지 제목 등)처럼 미리 모르는 글자에는 세리프 토큰을 쓰지 않는다.
public struct AppFontProvider: FontProviding {
    public let serifScript: SerifScript

    /// - Parameter serifScript: 앱 언어에 맞는 문자 체계. 간체는 `.simplifiedChinese`, 번체는 `.traditionalChinese`, 그 밖은 `.korean`.
    public init(serifScript: SerifScript = .korean) {
        AppFontRegistry.registerIfNeeded()
        self.serifScript = serifScript
    }

    public func font(size: CGFloat, weight: Font.Weight, design: Font.Design) -> Font {
        guard design == .serif else {
            return .system(size: size, weight: weight, design: design)
        }
        // 스케일링은 상위 ScaledMetric 에서 이미 적용되므로 크기를 그대로 쓴다(CustomFontProvider 와 같다).
        // 파일에 없는 글자는 iOS 가 대체 서체로 그린다. 기본 대체는 보통 굵기라 제목의 굵기가 섞여 보이므로,
        // 대체 서체를 같은 크기의 굵은 시스템 서체로 지정한다.
        let fallback = UIFont.systemFont(ofSize: size, weight: .bold).fontDescriptor
        let descriptor = UIFontDescriptor(name: serifScript.postScriptName, size: size)
            .addingAttributes([.cascadeList: [fallback]])
        return Font(UIFont(descriptor: descriptor, size: size))
    }

    public func naturalLineHeight(size: CGFloat, weight: Font.Weight, design: Font.Design) -> CGFloat {
        guard design == .serif, let serif = UIFont(name: serifScript.postScriptName, size: size) else {
            return UIFont.systemFont(ofSize: size, weight: weight.uiFontWeight).lineHeight
        }
        return serif.lineHeight
    }
}
