//
//  PrivacyPolicyLink.swift
//  Settings
//

import Domain
import Foundation

/// 개인정보 처리방침 페이지(심사 가이드라인 5.1.1(i)). 앱 언어를 `?lang=` 로 붙여 그 언어로 연다.
///
/// 페이지는 7개 언어가 한 파일에 있고 `lang` 값(`AppLanguage.rawValue`)으로 언어를 고른다.
enum PrivacyPolicyLink {
    static func url(language: AppLanguage) -> URL? {
        guard var components = URLComponents(string: Address.privacyPolicy) else {
            return nil
        }
        components.queryItems = [URLQueryItem(name: QueryKey.language, value: language.rawValue)]
        return components.url
    }

    private enum Address {
        static let privacyPolicy = "https://olivebridge.net/allends/privacy.html"
    }

    private enum QueryKey {
        static let language = "lang"
    }
}
