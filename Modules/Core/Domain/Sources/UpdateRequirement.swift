//
//  UpdateRequirement.swift
//  Domain
//

/// 지금 앱 버전에 대한 업데이트 요구.
public enum UpdateRequirement: Equatable, Sendable {
    /// 최신이거나 정책이 없다.
    case none
    /// 최신 버전보다 낮다. 닫을 수 있는 안내를 보인다.
    case recommended
    /// 최소 버전보다 낮다. 업데이트 전에는 앱을 쓸 수 없다.
    case required
}
