//
//  Components.Schemas.Religion+Domain.swift
//  Data
//

import Domain
import Networking

extension Components.Schemas.Religion {
    /// 양쪽 모두 `switch` 로 빠짐없이 나열해, 서버나 앱에 종교 구분이 늘면 컴파일 단계에서 드러나게 한다.
    var domain: Domain.Religion {
        switch self {
        case .christianity: .christianity
        case .islam: .islam
        case .buddhism: .buddhism
        case .hinduism: .hinduism
        case .ethnic: .ethnic
        case .nonreligious: .nonreligious
        case .other: .other
        case .unknown: .unknown
        }
    }
}
