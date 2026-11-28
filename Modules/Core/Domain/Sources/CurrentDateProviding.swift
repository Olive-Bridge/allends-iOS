//
//  CurrentDateProviding.swift
//  Domain
//

/// 지금 기기 현지의 날짜를 준다. 시계에 기대지 않고 테스트하기 위해 주입한다.
///
/// 앱은 기기 달력·시간대로 구현하고(App 의 `SystemCurrentDateProvider`),
/// 테스트는 DomainTesting 의 `StubCurrentDateProvider` 를 쓴다.
public protocol CurrentDateProviding: Sendable {
    func today() -> LocalDate
}
