//
//  AppRouteTests.swift
//  AllEndsTests
//

@testable import AllEnds
import MyPrayerInterface
import Navigation
import Testing
import WorldInterface

@Suite("AppRoute")
struct AppRouteTests {
    @Test("WorldRoute 는 world 로 감싼다")
    func init_worldRoute_wrapsAsWorld() {
        #expect(AppRoute(WorldRoute.country(iso2: "1")) == .world(.country(iso2: "1")))
    }

    @Test("MyPrayerRoute 는 myPrayer 로 감싼다")
    func init_myPrayerRoute_wrapsAsMyPrayer() {
        #expect(AppRoute(MyPrayerRoute.prayedCountries) == .myPrayer(.prayedCountries))
    }

    @Test("앱이 모르는 Route 면 nil 이다")
    func init_unknownRoute_returnsNil() {
        #expect(AppRoute(UnknownRoute.somewhere) == nil)
    }
}

private enum UnknownRoute: Route {
    case somewhere
}
