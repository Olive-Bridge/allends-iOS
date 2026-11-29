//
//  PushPayload.swift
//  AllEnds
//

import Foundation

/// 푸시 알림 payload 해석.
///
/// 서버(`Server/app/services/push.py`)는 긴급 지정 알림에 `{"type": "emergency", "iso2", "date"}` 를 보낸다.
/// 그 나라의 국가 상세 딥링크(`allends://world/countries/{ISO2}`)로 바꿔 `AppRouter.handle(_:)` 에 넘긴다.
/// 상세에도 기도 버튼이 있으므로 날짜(`date`)는 쓰지 않는다. 키 이름은 서버와 합의한 값이다. 바뀌면 `Key` 만 고친다.
///
/// payload 는 외부 입력이다. 모르는 `type` 이나 대문자 두 글자가 아닌 `iso2` 는 무시한다.
/// 딥링크 생성 함수가 따로 없어 `URLComponents` 로 만든다. 스킴은 Info.plist 에서 읽는다. 경로는 `DeepLinkParser` 가
/// 읽는 형식과 같아야 하고, `PushPayloadTests` 가 파서로 다시 읽어 확인한다.
enum PushPayload {
    /// 알림을 탭했을 때 열 링크. 열 곳이 없으면 `nil` 이다.
    ///
    /// - Parameter bundle: 딥링크 스킴을 읽을 번들. 스킴은 Info.plist 의 `CFBundleURLTypes` 하나에서만 온다
    ///   (Tuist 가 `AppConstants.urlScheme` 으로 채운다).
    static func destination(from userInfo: [AnyHashable: Any], bundle: Bundle = .main) -> URL? {
        guard
            userInfo[Key.type] as? String == PayloadType.emergency,
            let iso2 = userInfo[Key.iso2] as? String,
            isCountryCode(iso2),
            let scheme = urlScheme(in: bundle)
        else {
            return nil
        }
        var components = URLComponents()
        components.scheme = scheme
        components.host = Link.world
        components.path = Link.separator + [Link.countries, iso2].joined(separator: Link.separator)
        return components.url
    }

    /// Info.plist 에 선언한 첫 커스텀 URL 스킴.
    static func urlScheme(in bundle: Bundle) -> String? {
        let types = bundle.object(forInfoDictionaryKey: InfoKey.urlTypes) as? [[String: Any]]
        let schemes = types?.first?[InfoKey.urlSchemes] as? [String]
        return schemes?.first
    }

    /// 대문자 ASCII 두 글자(ISO 3166-1 alpha-2).
    private static func isCountryCode(_ value: String) -> Bool {
        value.count == CountryCode.length && value.allSatisfy { $0.isASCII && $0.isUppercase }
    }

    private enum Key {
        static let type = "type"
        static let iso2 = "iso2"
    }

    private enum PayloadType {
        static let emergency = "emergency"
    }

    private enum CountryCode {
        static let length = 2
    }

    private enum InfoKey {
        static let urlTypes = "CFBundleURLTypes"
        static let urlSchemes = "CFBundleURLSchemes"
    }

    /// `DeepLinkParser` 가 읽는 국가 상세 경로.
    private enum Link {
        static let world = "world"
        static let countries = "countries"
        static let separator = "/"
    }
}
