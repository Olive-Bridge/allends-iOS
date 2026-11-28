//
//  AppLanguage+Resolve.swift
//  Domain
//

import Foundation

public extension AppLanguage {
    /// 기기 선호 언어 목록(BCP 47, 예: `Locale.preferredLanguages`)에서 앱 언어를 고른다.
    ///
    /// 앞에서부터 보고 처음 맞는 것을 쓴다. 맞는 것이 없으면 `fallback`.
    /// - 중국어·광둥어(`yue`): 스크립트 `Hans` 나 지역 CN·SG 는 간체, 스크립트 `Hant` 나 지역 TW·HK·MO 는 번체.
    ///   스크립트는 `Locale.Language` 가 채운 값을 따른다(태그에 없으면 Foundation 이 추정한다. `zh` 는 간체).
    ///   스크립트도 지역도 맞지 않으면 다음 언어로 넘어간다.
    /// - 그 밖에는 언어 부분만 본다(`pt-BR` → 포르투갈어).
    static func resolve(preferredLanguages: [String]) -> AppLanguage {
        for tag in preferredLanguages {
            if let language = match(Locale.Language(identifier: tag)) {
                return language
            }
        }
        return fallback
    }

    private static func match(_ language: Locale.Language) -> AppLanguage? {
        guard let code = language.languageCode?.identifier else {
            return nil
        }
        guard Chinese.languageCodes.contains(code) else {
            return AppLanguage(rawValue: code)
        }
        if let script = language.script?.identifier {
            if script == Chinese.simplifiedScript {
                return .simplifiedChinese
            }
            if script == Chinese.traditionalScript {
                return .traditionalChinese
            }
        }
        guard let region = language.region?.identifier else {
            return nil
        }
        if Chinese.simplifiedRegions.contains(region) {
            return .simplifiedChinese
        }
        if Chinese.traditionalRegions.contains(region) {
            return .traditionalChinese
        }
        return nil
    }
}

private enum Chinese {
    /// 중국어와 광둥어. 광둥어(`yue-Hant-HK`)는 앱에 따로 없어 같은 한자 표기(간체·번체)로 보낸다.
    static let languageCodes: Set<String> = ["zh", "yue"]
    static let simplifiedScript = "Hans"
    static let traditionalScript = "Hant"
    static let simplifiedRegions: Set<String> = ["CN", "SG"]
    static let traditionalRegions: Set<String> = ["TW", "HK", "MO"]
}
