//
//  CountryShareLink.swift
//  Domain
//

import Foundation

/// 나라 화면의 공유 주소(`https://allends.olivebridge.net/world/countries/MM?lang=ko`).
///
/// 앱이 있으면 유니버설 링크로 앱의 그 나라 화면이, 없으면 같은 주소의 웹페이지가 열린다.
/// 주소 형식은 웹페이지(서버 저장소 `share/`)·안드로이드 앱과 같아야 한다.
public enum CountryShareLink {
    /// 공유 주소의 도메인. 앱이 여는 웹 주소도 이 도메인뿐이다(`DeepLinkParser`).
    /// `AppConstants.shareHost`(Associated Domains)와 같은 값이다. 바꾸면 함께 바꾼다.
    public static let host = "allends.olivebridge.net"

    /// - Parameters:
    ///   - iso2: ISO 3166-1 alpha-2 코드. 주소에는 대문자로 넣는다.
    ///   - language: 웹페이지를 보일 언어. 앱은 자기 언어를 쓰므로 이 값을 읽지 않는다.
    public static func url(iso2: String, language: AppLanguage) -> URL? {
        var components = URLComponents()
        components.scheme = Address.scheme
        components.host = host
        components.path = Address.countriesPath + iso2.uppercased()
        components.queryItems = [URLQueryItem(name: Address.languageQuery, value: language.rawValue)]
        return components.url
    }

    private enum Address {
        static let scheme = "https"
        static let countriesPath = "/world/countries/"
        static let languageQuery = "lang"
    }
}
