//
//  AllEndsSmokeUITests.swift
//  AllEndsUITests
//

import XCTest

/// 앱을 실제로 띄워 탭 전환과 딥링크가 이어지는지만 확인하는 스모크 테스트.
///
/// 세부 분기는 유닛 테스트(`AppRouterTests`, `DeepLinkParserTests`)가 맡는다. 여기서는 조립이 E2E 로 통하는지만 본다.
/// 탭 화면은 실제 서버를 부르지만 여기서는 탭 라벨과 화면 전환만 보므로 고정 데이터 없이 띄운다.
/// 서버 응답 때문에 결과가 흔들리게 되면 실행 인자로 네트워크 대신 고정 데이터를 쓰게 하는 분기를 앱에 더한다.
@MainActor
final class AllEndsSmokeUITests: XCTestCase {
    private var app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // 탭은 한국어 라벨로 찾는다. 시뮬레이터 언어와 상관없이 같은 라벨이 나오도록 언어를 고정한다.
        app.launchArguments = Language.korean
        app.launch()
    }

    override func tearDown() async throws {
        // `open(_:)` 로 딥링크를 연 뒤에는 XCTest 가 프로세스(pid 0)를 잃어 terminate() 가 실패한다(CI, iPhone Duo).
        // 실행 중으로 보일 때만 끝낸다. 남은 실행은 다음 테스트의 launch() 가 끝낸다.
        guard app.state != .notRunning, app.state != .unknown else {
            return
        }
        app.terminate()
    }

    func testSwitchingTabs_selectsEachTab() {
        for label in TabLabel.all {
            let tab = tabButton(label)
            XCTAssertTrue(tab.waitForExistence(timeout: Timeout.element), "\(label) 탭이 없습니다.")
            tab.tap()
            XCTAssertTrue(tab.isSelected, "\(label) 탭이 선택되지 않았습니다.")
        }
    }

    /// 다른 탭에 있다가 나라 상세 딥링크를 열면 세계 탭으로 옮겨 그 나라 화면을 보여 준다.
    func testDeepLinkToCountry_selectsWorldTabAndShowsCountry() throws {
        let settings = tabButton(TabLabel.settings)
        XCTAssertTrue(settings.waitForExistence(timeout: Timeout.element))
        settings.tap()

        try app.open(countryURL(iso2: DeepLinkPath.countryISO2))

        try XCTAssertTrue(countryTitle(iso2: DeepLinkPath.countryISO2).waitForExistence(timeout: Timeout.element))
        XCTAssertTrue(tabButton(TabLabel.world).isSelected)
    }

    /// 나라 상세를 보는 중에 다른 나라 링크를 열면 그 나라로 바뀐다(이전 나라의 화면 상태가 남지 않는다).
    /// `app.open(_:)` 은 앱을 새로 띄워 이 상황을 재현하지 못하므로, 떠 있는 앱에 시스템이 링크를 넘기게 한다.
    func testDeepLinkToAnotherCountry_replacesShownCountry() throws {
        XCTAssertTrue(tabButton(TabLabel.world).waitForExistence(timeout: Timeout.element))
        try XCUIDevice.shared.system.open(countryURL(iso2: DeepLinkPath.countryISO2))
        try XCTAssertTrue(countryTitle(iso2: DeepLinkPath.countryISO2).waitForExistence(timeout: Timeout.element))

        try XCUIDevice.shared.system.open(countryURL(iso2: DeepLinkPath.anotherCountryISO2))

        let anotherTitle = try countryTitle(iso2: DeepLinkPath.anotherCountryISO2)
        XCTAssertTrue(anotherTitle.waitForExistence(timeout: Timeout.element))
    }

    /// 나라 상세는 국가명을 제목으로 보여 준다. 앱 언어를 한국어로 고정했으므로 한국어 국가명이다.
    private func countryTitle(iso2: String) throws -> XCUIElement {
        let locale = Locale(identifier: Language.localeIdentifier)
        return try app.staticTexts[XCTUnwrap(locale.localizedString(forRegionCode: iso2))]
    }

    /// 탭 버튼을 탭 바 안으로 좁히지 않고 찾는다.
    ///
    /// 화면이 넓은 기기(iPhone Duo 펼침 등)에서는 탭이 옆 막대로 그려져 `TabBar` 요소가 없다.
    /// 버튼과 선택 상태는 같으므로 라벨로만 찾는다(CI 가 iPhone Duo 에서 돌아 실패했다).
    private func tabButton(_ label: String) -> XCUIElement {
        app.buttons[label].firstMatch
    }

    /// 스킴은 `AppConstants.urlScheme` 이 이 타깃 Info.plist 로 넘어온 값이다(`Target.uiTestTarget`).
    private func countryURL(iso2: String) throws -> URL {
        let scheme = try XCTUnwrap(
            Bundle(for: Self.self).object(forInfoDictionaryKey: InfoKey.appURLScheme) as? String,
            "UI 테스트 타깃 Info.plist 에 \(InfoKey.appURLScheme) 이 없습니다."
        )
        return try XCTUnwrap(URL(string: "\(scheme)://world/countries/\(iso2)"))
    }
}

/// `AppTab.title` 과 같은 순서·문구.
private enum TabLabel {
    static let today = "오늘"
    static let world = "세계 현황"
    static let myPrayer = "나의 기도"
    static let settings = "설정"

    static let all = [today, world, myPrayer, settings]
}

private enum Language {
    static let localeIdentifier = "ko_KR"
    /// 앱 안에서 고른 언어도 한국어로 고정한다. 화면 문구는 이 값을 따르므로, 이전 실행에서 다른 언어를 골라 두었어도
    /// 한국어로 뜬다. UI 테스트는 앱 모듈을 import 하지 않아 상수를 가져올 수 없으므로 저장 형식을 그대로 적는다.
    /// 다음 둘 중 하나가 바뀌면 여기도 바꾼다(안 바꾸면 고정이 조용히 풀려 이전에 고른 언어로 뜬다).
    /// - 키: `UserDefaultsKeyValueStore` 의 접두사 `persistence.` + `LocalAppLanguageRepository` 의 `selectedLanguage`
    /// - 값: `KeyValueStore+Codable` 이 `String?` 을 JSON 으로 쓴 `"ko"` 를 plist 데이터(`<…>`, 16진수)로 적은 것
    static let selectedLanguageKey = "-persistence.selectedLanguage"
    static let selectedKorean = "<226b6f22>"
    static let korean = [
        "-AppleLanguages", "(ko)", "-AppleLocale", localeIdentifier, selectedLanguageKey, selectedKorean,
    ]
}

private enum InfoKey {
    static let appURLScheme = "APP_URL_SCHEME"
}

private enum DeepLinkPath {
    static let countryISO2 = "KR"
    static let anotherCountryISO2 = "MM"
}

private enum Timeout {
    static let element: TimeInterval = 10
}
