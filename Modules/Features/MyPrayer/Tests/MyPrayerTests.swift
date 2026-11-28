//
//  MyPrayerTests.swift
//  MyPrayerTests
//

import MyPrayerInterface
import Testing

/// 테스트 타깃이 비지 않게 스캐폴드가 만든 자리표시 테스트다. 실제 동작을 테스트하면 지운다.
@Suite("MyPrayer")
struct MyPrayerTests {
    @Test("같은 Route 는 같다")
    func route_sameCase_isEqual() {
        #expect(MyPrayerRoute.main == .main)
    }

    @Test("새 Route 도 같은 case 끼리 같고 main 과는 다르다")
    func route_newCase_isEqualToItselfOnly() {
        #expect(MyPrayerRoute.prayedCountries == .prayedCountries)
        #expect(MyPrayerRoute.prayedCountries != .main)
    }
}
