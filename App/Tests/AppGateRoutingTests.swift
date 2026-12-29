//
//  AppGateRoutingTests.swift
//  AllEndsTests
//

@testable import AllEnds
import Domain
import Foundation
import Testing
import WorldInterface

/// 덮는 화면 판정이 딥링크 미루기·모달 닫기·막지 않을 때의 작업에 반영되는지(`AppDelegate.gateDidChange`).
@MainActor
@Suite("앱 게이트와 라우팅")
struct AppGateRoutingTests {
    private let delegate = AppDelegate()
    private let detailPath: [AppRoute] = [.world(.country(iso2: "KR"))]

    init() {
        delegate.router.markReady()
    }

    @Test("처음 판정하기 전에 온 링크는 미룬다")
    func handle_beforeFirstGate_defers() throws {
        try delegate.router.handle(Self.link)

        #expect(delegate.router[path: .world].isEmpty)
    }

    @Test("강제 업데이트 중에 온 링크는 열지 않는다")
    func handle_whileRequiredUpdate_defers() throws {
        try delegate.gateDidChange(to: .requiredUpdate(Fixture.policy()))

        try delegate.router.handle(Self.link)

        #expect(delegate.router[path: .world].isEmpty)
    }

    @Test("닫을 수 없는 공지 중에 온 링크는 열지 않는다")
    func handle_whileBlockingNotice_defers() throws {
        delegate.gateDidChange(to: .blockingNotice(Fixture.notice(isDismissible: false)))

        try delegate.router.handle(Self.link)

        #expect(delegate.router[path: .world].isEmpty)
    }

    @Test("막는 화면이 풀리면 미룬 링크를 연다")
    func gateLifted_opensDeferredLink() throws {
        try delegate.gateDidChange(to: .requiredUpdate(Fixture.policy()))
        try delegate.router.handle(Self.link)

        delegate.gateDidChange(to: .none)

        #expect(delegate.router[path: .world] == detailPath)
    }

    @Test("강제 업데이트 중에 온 공유 주소도 미뤘다가 풀리면 연다")
    func gateLifted_opensDeferredShareLink() throws {
        try delegate.gateDidChange(to: .requiredUpdate(Fixture.policy()))
        try delegate.router.handle(#require(CountryShareLink.url(iso2: "KR", language: .korean)))
        try #require(delegate.router[path: .world].isEmpty)

        delegate.gateDidChange(to: .none)

        #expect(delegate.router[path: .world] == detailPath)
    }

    @Test("권장 업데이트는 링크를 막지 않는다")
    func handle_whileRecommendedUpdate_opens() throws {
        try delegate.gateDidChange(to: .recommendedUpdate(Fixture.policy()))

        try delegate.router.handle(Self.link)

        #expect(delegate.router[path: .world] == detailPath)
    }

    @Test("덮는 화면이 뜨면 열린 모달을 닫는다")
    func gateShown_dismissesModal() throws {
        delegate.router.presented = Self.modal

        try delegate.gateDidChange(to: .recommendedUpdate(Fixture.policy()))

        #expect(delegate.router.presented == nil)
    }

    @Test("덮는 화면이 없으면 열린 모달을 그대로 둔다(콜드 스타트 첫 판정)")
    func gateNone_keepsModal() {
        let modal = Self.modal
        delegate.router.presented = modal

        delegate.gateDidChange(to: .none)

        #expect(delegate.router.presented?.id == modal.id)
    }

    @Test("막는 화면이면 막지 않을 때의 작업을 부르지 않는다(알림 권한 창이 강제 업데이트 위에 뜨지 않게)")
    func blockingGate_doesNotCallWhenUnblocked() throws {
        var calls = 0

        try delegate.gateDidChange(to: .requiredUpdate(Fixture.policy())) { calls += 1 }
        delegate.gateDidChange(to: .blockingNotice(Fixture.notice(isDismissible: false))) { calls += 1 }

        #expect(calls == 0)
    }

    @Test("강제 업데이트가 풀리면 막지 않을 때의 작업을 한 번 부른다")
    func gateLifted_callsWhenUnblockedOnce() throws {
        var calls = 0
        try delegate.gateDidChange(to: .requiredUpdate(Fixture.policy())) { calls += 1 }

        delegate.gateDidChange(to: .none) { calls += 1 }

        #expect(calls == 1)
    }

    private static let modal = PresentedRoute(root: .world(.country(iso2: "JP")), style: .sheet)

    private static var link: URL {
        get throws {
            try #require(URL(string: "allends://world/countries/KR"))
        }
    }
}

private enum Fixture {
    static func policy() throws -> UpdatePolicy {
        try UpdatePolicy(
            minimumVersion: #require(AppVersion(string: "2.0")),
            latestVersion: #require(AppVersion(string: "2.0")),
            storeURL: #require(URL(string: "https://apps.apple.com/app/id0"))
        )
    }

    static func notice(isDismissible: Bool) -> Notice {
        Notice(
            id: 1,
            title: "점검",
            body: "",
            url: nil,
            isDismissible: isDismissible,
            startsAt: Date(timeIntervalSince1970: 0),
            endsAt: nil
        )
    }
}
