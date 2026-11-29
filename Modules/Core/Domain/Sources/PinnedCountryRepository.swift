//
//  PinnedCountryRepository.swift
//  Domain
//

/// 세계 탭에서 위에 고정한 나라. 세계 탭과 국가 상세가 같은 값을 쓴다.
///
/// 순서는 사용자가 정한 대로 유지하고 같은 나라는 한 번만 남는다.
/// 저장소 실패는 구현이 보고하고, 읽기는 빈 목록으로 둔다.
public protocol PinnedCountryRepository: Sendable {
    /// 고정한 나라의 ISO2. 앞이 위다.
    func pinnedISO2s() -> [String]
    /// 고정한 나라를 이 순서로 바꾼다. 중복은 처음 것만 남긴다.
    func setPinned(_ iso2s: [String])
}
