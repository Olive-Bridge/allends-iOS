//
//  TodayRepository.swift
//  Domain
//

/// 날짜별 기도할 나라.
///
/// 저장본(`cached…`)과 서버(`refresh…`)를 나눈다. 화면은 저장본을 먼저 보이고 서버 결과로 바꾼다.
/// 서버가 실패해도 `refresh…` 는 저장본으로 대신하지 않는다. 대체는 부르는 쪽이 `cached…` 로 한다.
public protocol TodayRepository: Sendable {
    /// 기기에 저장된 그 날의 나라. 서버에 가지 않는다. 없거나 읽지 못하면 `nil`.
    func cachedCountry(on date: LocalDate) async -> TodayCountry?
    /// 서버에서 받아 저장하고 돌려준다.
    func refreshCountry(on date: LocalDate) async throws(TodayError) -> TodayCountry
}
