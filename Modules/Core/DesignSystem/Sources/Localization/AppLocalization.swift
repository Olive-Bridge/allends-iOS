//
//  AppLocalization.swift
//  DesignSystem
//

import Foundation
import os

/// 화면 문구를 찾을 앱 언어.
///
/// `Bundle` 은 실행할 때 정한 언어(`AppleLanguages`)로만 문구를 찾고, 실행 중에는 바뀌지 않는다.
/// 앱 안에서 언어를 고르면 바로 바뀌도록, 고른 언어의 `.lproj` 하위 번들에서 찾는다.
/// 모듈마다 `Bundle.localizedModule`(이 함수로 `.module` 을 감싼다)을 두고, 문구는 그 번들로 만든다.
///
/// 언어는 앱 설정이 정한다(`setLanguageCode(_:)`). 문구는 뷰·뷰 모델·알림 예약처럼 환경 값이 닿지 않는 곳에서도
/// 만들어지므로 주입 대신 이 한 곳에 둔다. 값은 언어 코드 하나뿐이고 락으로 감싼다.
public nonisolated enum AppLocalization {
    /// 문구를 찾을 언어 코드(`ko`, `zh-Hans` 등). `nil` 이면 실행할 때 정한 언어를 쓴다.
    public static func setLanguageCode(_ code: String?) {
        state.withLock { $0.code = code }
    }

    /// 날짜·수를 쓸 앱 언어의 로케일. 언어를 정하지 않았으면 기기 로케일이다.
    /// 뷰는 환경의 `locale` 과 같은 값이고, 환경이 닿지 않는 곳(뷰 모델·형식 함수의 기본값)에서 쓴다.
    public static var locale: Locale {
        state.withLock { $0.code }.map(Locale.init(identifier:)) ?? .current
    }

    /// `base` 번들 안에서 지금 언어의 하위 번들. 그 언어의 문구가 없으면 `base` 를 그대로 준다.
    public static func bundle(for base: Bundle) -> Bundle {
        bundle(for: base, languageCode: state.withLock { $0.code })
    }

    /// `base` 번들 안에서 `languageCode` 의 하위 번들. `nil` 이거나 그 언어의 `.lproj` 가 없으면 `base` 를 준다.
    /// 지금 언어를 바꾸지 않고 조회만 하므로, 테스트가 다른 테스트의 문구 언어를 흔들지 않고 쓸 수 있다.
    public static func bundle(for base: Bundle, languageCode code: String?) -> Bundle {
        guard let code else { return base }
        return state.withLock { state in
            let key = CacheKey(path: base.bundlePath, code: code)
            if let cached = state.bundles[key] {
                return cached
            }
            let localized = base.path(forResource: code, ofType: Resource.projectType)
                .flatMap(Bundle.init(path:)) ?? base
            state.bundles[key] = localized
            return localized
        }
    }

    private static let state = OSAllocatedUnfairLock(initialState: State())

    private nonisolated struct State {
        var code: String?
        var bundles: [CacheKey: Bundle] = [:]
    }

    private nonisolated struct CacheKey: Hashable {
        let path: String
        let code: String
    }

    private nonisolated enum Resource {
        static let projectType = "lproj"
    }
}
