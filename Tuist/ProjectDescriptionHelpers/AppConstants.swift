//
//  AppConstants.swift
//  ProjectDescriptionHelpers
//

import ProjectDescription

/// 프로젝트 전역에서 공유하는 값.
///
/// 환경(Debug/Release)에 따라 달라지지 않는 것만 여기에 둔다.
/// 환경마다 갈리는 값은 Configurations/*.xcconfig 로 간다.
public enum AppConstants {
    /// 앱 이름. 템플릿으로 새 프로젝트를 만들 때는 직접 고치지 말고 `Scripts/rename.sh` 로 바꾼다.
    ///
    /// 앱 타깃·워크스페이스 이름과 빌드 설정 APP_NAME 이 모두 이 값에서 나온다.
    /// 워크스페이스 스킴은 "\(appName)-Workspace" 가 되고, 스크립트가 `.claude/scripts/xcbuild.sh` 의
    /// SCHEME, `@testable import`, 헤더 주석까지 함께 바꾼다. 스크립트는 아래 네 값을 옛 값으로 읽는다.
    public static let appName = "AllEnds"
    public static let bundleIDPrefix = "com.olivebridge"
    public static let organizationName = "Olive Bridge"
    /// Apple 개발자 팀 ID. 자동 서명에 쓴다. 비밀값이 아니다(서명된 앱에 그대로 들어 있다).
    public static let developmentTeam = "4QUWH828P3"
    /// 기기 언어별 홈 화면 이름. 여기 없는 언어의 기기는 `appName` 을 쓴다(`Scripts/localized-display-names.sh`).
    /// 언어별 App Store 이름 "AllEnds - <이름>" 의 뒷부분과 같게 둔다(설정 탭 제목 위의 앱 이름 문구와도 같다).
    /// 이름에 공백을 넣지 않는다. 빌드 설정 한 줄에 "언어=이름" 을 공백으로 이어 넘긴다.
    public static let localizedAppNames: KeyValuePairs<String, String> = [
        "ko": "땅끝기도",
        "zh-Hans": "宣教代祷",
        "zh-Hant": "宣教代禱",
    ]
    public static let deploymentTargets: DeploymentTargets = .iOS("17.0")
    public static let destinations: Destinations = .iOS
    /// 앱의 커스텀 URL 스킴(`allends://home/items/42`). `Scripts/rename.sh` 가 앱 이름 소문자로 바꾼다.
    ///
    /// 앱 타깃의 Info.plist(`CFBundleURLTypes`)에만 등록한다. 데모 앱은 등록하지 않는다.
    /// 앱 코드는 스킴을 비교하지 않는다. 테스트·문서의 URL 리터럴은 일관성을 위해 스크립트가 함께 바꾼다.
    public static let urlScheme = "allends"
    /// 유니버설 링크 도메인. 앱 타깃의 entitlements(Associated Domains)에만 쓴다.
    /// 앱 코드의 `CountryShareLink.host`(Domain)와 같은 값이다. 바꾸면 함께 바꾼다.
    public static let shareHost = "allends.olivebridge.net"

    /// 앱이 제공하는 7개 언어(기획서 "다국어"). 한국어가 원문이고 나머지는 번역이다.
    ///
    /// 앱 Info.plist 의 `CFBundleLocalizations` 로 들어가 iOS 설정의 앱별 언어 목록이 된다.
    /// 이 목록에 없는 언어를 쓰는 기기는 개발 지역(영어)으로 떨어진다. 기획서의 "없으면 영어" 규칙이다.
    public static let supportedLanguages = ["ko", "en", "es", "pt", "zh-Hans", "zh-Hant", "fr"]

    /// 앱과 데모 앱 Info.plist 에 `$(KEY)` 로 넣는 클라이언트 키 이름(`InfoPlist.runnable`).
    ///
    /// 값은 `Configurations/ClientKeys.xcconfig` 에서 온다. 키를 더하거나 뺄 때는
    /// `Configurations/ClientKeys.xcconfig.example` 과 함께 바꾼다.
    /// 환경 설정(`API_BASE_URL`, `LOG_LEVEL`)은 클라이언트 키가 아니므로 여기 두지 않는다.
    /// AllEnds 는 아직 앱 번들에 넣을 클라이언트 키가 없다(Joshua Project 키는 서버에만 있다).
    public static let clientKeys: [String] = []

    /// 모듈 이름으로 번들 ID 를 만든다.
    public static func bundleID(for name: String) -> String {
        "\(bundleIDPrefix).\(name.lowercased())"
    }
}
