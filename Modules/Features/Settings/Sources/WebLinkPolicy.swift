//
//  WebLinkPolicy.swift
//  Settings
//

import Foundation

/// 앱 안 웹 화면에서 누른 링크를 웹뷰 안에서 열지, 시스템(Safari·메일)에 넘길지 정한다.
///
/// 허용한 호스트의 https 주소만 안에서 열고, 다른 호스트와 `mailto:` 같은 스킴은 바깥으로 넘긴다.
/// http 는 ATS 가 막아 안에서 열면 오류 화면만 뜨므로 바깥으로 넘긴다.
enum WebLinkPolicy {
    enum Decision: Equatable {
        case allow
        case openExternally
    }

    static func decision(for url: URL, allowedHost: String) -> Decision {
        guard let scheme = url.scheme?.lowercased(), Scheme.web.contains(scheme),
              let host = url.host(), host.caseInsensitiveCompare(allowedHost) == .orderedSame
        else {
            return .openExternally
        }
        return .allow
    }

    private enum Scheme {
        static let web: Set<String> = ["https"]
    }
}
