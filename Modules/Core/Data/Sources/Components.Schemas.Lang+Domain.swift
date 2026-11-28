//
//  Components.Schemas.Lang+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.Lang {
    /// 앱 언어를 서버 요청의 `lang` 값으로 바꾼다.
    ///
    /// 양쪽 모두 `switch` 로 빠짐없이 나열해, 서버나 앱에 언어가 늘면 컴파일 단계에서 드러나게 한다.
    init(_ language: AppLanguage) {
        switch language {
        case .korean: self = .ko
        case .english: self = .en
        case .spanish: self = .es
        case .portuguese: self = .pt
        case .simplifiedChinese: self = .zhHans
        case .traditionalChinese: self = .zhHant
        case .french: self = .fr
        }
    }

    /// 서버 응답의 언어(예: 콘텐츠가 영어로 대신 내려온 경우의 `content.lang`)를 앱 언어로 바꾼다.
    var appLanguage: AppLanguage {
        switch self {
        case .ko: .korean
        case .en: .english
        case .es: .spanish
        case .pt: .portuguese
        case .zhHans: .simplifiedChinese
        case .zhHant: .traditionalChinese
        case .fr: .french
        }
    }
}
