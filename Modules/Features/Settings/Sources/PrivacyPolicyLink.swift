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

    /// 처리방침 화면이 안에서 여는 호스트. 언어 바꾸기·지원 페이지가 여기 있다.
    static let allowedHost = Address.host

    private enum Address {
        static let host = "olivebridge.net"
        /// 호스팅(Cloudflare Pages)이 `.html` 주소를 확장자 없는 주소로 308 리다이렉트하므로 처음부터 그 주소를 쓴다.
        static let privacyPolicy = "https://\(host)/allends/privacy"
    }

    private enum QueryKey {
        static let language = "lang"
    }
}
