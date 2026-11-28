//
//  SerifScript.swift
//  DesignSystem
//

/// 제목 세리프 서체(Noto Serif)가 맞출 문자 체계. 앱 언어마다 하나를 고른다.
///
/// 한국어·영어·스페인어·포르투갈어·프랑스어는 `korean` 하나로 덮는다. 이 파일에 라틴 글자(악센트 포함)가 함께 있다.
/// 간체와 번체는 같은 한자도 모양이 달라 파일을 나눈다.
public enum SerifScript: Sendable, CaseIterable {
    case korean
    case simplifiedChinese
    case traditionalChinese

    /// 서체 파일의 PostScript 이름. `Resources/Fonts/` 의 파일과 같아야 한다(`Scripts/font-subset.sh`).
    var postScriptName: String {
        switch self {
        case .korean: "NotoSerifKR-Bold"
        case .simplifiedChinese: "NotoSerifSC-Bold"
        case .traditionalChinese: "NotoSerifTC-Bold"
        }
    }
}
