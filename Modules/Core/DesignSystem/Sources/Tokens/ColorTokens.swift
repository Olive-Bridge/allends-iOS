//
//  ColorTokens.swift
//  DesignSystem
//

import SwiftUI

// MARK: - 1단계: 원시 팔레트 (Primitive)

/// 브랜드가 보유한 원색 목록. 값은 기획서(Product/기획서.md)의 "디자인" 표를 따른다.
///
/// 크림빛 바탕에 파스텔 남색을 강조색으로 쓰고, 다크 모드는 따뜻한 먹색 바탕이다.
/// 기획서 표에 없는 단계(눌림·비활성·옅은 강조 등)는 같은 색조에서 골랐고,
/// 대비 기준은 `ColorTokenContrastPairs` 와 테스트가 지킨다.
///
/// 화면 코드는 직접 참조하지 않는다. 항상 아래 `ColorTokens`의 시맨틱 토큰만
/// 사용해야 팔레트 교체 시 영향 범위가 이 파일로 한정된다.
/// 그래서 모듈 밖으로 공개하지 않는다. 규칙을 문서가 아니라 컴파일러가 지킨다.
/// 다른 팔레트가 필요한 테마는 `ColorTokens` 를 직접 구성한다.
enum ColorPalette {
    // Light - 바탕·글자
    static let cream = Color(rgb: 0xFBF6EF)
    static let white = Color(rgb: 0xFFFFFF)
    static let creamPressed = Color(rgb: 0xF4EEE5)
    static let creamMuted = Color(rgb: 0xF6F0E7)
    static let creamLine = Color(rgb: 0xF1EAE0)
    static let creamBorder = Color(rgb: 0xE6DED2)
    static let warmGray = Color(rgb: 0x96908A)
    static let warmGrayDisabled = Color(rgb: 0xC2BCB2)
    static let ink = Color(rgb: 0x2A2D3A)
    /// 처음 값 0x77736D 는 크림 바탕에서 4.38:1 이라 4.5:1 을 넘도록 한 단계 어둡게 했다(기획서도 반영).
    static let inkSecondary = Color(rgb: 0x74706A)
    static let inkTertiary = Color(rgb: 0x8E8981)

    // Dark - 바탕·글자
    static let charcoal = Color(rgb: 0x161513)
    static let charcoalCard = Color(rgb: 0x201F1C)
    static let charcoalPressed = Color(rgb: 0x2A2925)
    static let charcoalLine = Color(rgb: 0x302E2A)
    static let charcoalBorder = Color(rgb: 0x3A3833)
    static let charcoalBorderStrong = Color(rgb: 0x77726B)
    static let charcoalDisabled = Color(rgb: 0x5A5650)
    static let paper = Color(rgb: 0xECE8E1)
    static let paperSecondary = Color(rgb: 0xA8A29A)
    static let paperTertiary = Color(rgb: 0x7A756E)
    static let paperOnFill = Color(rgb: 0xF3F0EA)

    // Accent (파스텔 남색)
    static let navy = Color(rgb: 0x566FB3)
    static let navyPressed = Color(rgb: 0x485E9C)
    static let navyDisabled = Color(rgb: 0xC9D1E8)
    static let navySubtle = Color(rgb: 0xF7F8FC)
    static let navyOnFillSecondary = Color(rgb: 0xE0E6F5)
    static let navyLight = Color(rgb: 0xA7B4DA)
    static let navyLightPressed = Color(rgb: 0xBCC6E3)
    static let navyDeep = Color(rgb: 0x3E4B74)
    static let navyDeepPressed = Color(rgb: 0x34406A)
    static let navyDeepDisabled = Color(rgb: 0x2E3550)
    static let navyDeepSubtle = Color(rgb: 0x262B3D)
    static let navyDeepOnFillSecondary = Color(rgb: 0xC9CFE2)

    // 기도제목 번호
    static let prayerNumber = Color(rgb: 0x8C5521)
    static let prayerNumberBackground = Color(rgb: 0xF8E6D2)
    static let prayerNumberDark = Color(rgb: 0xE8B98A)
    static let prayerNumberBackgroundDark = Color(rgb: 0x3A2D22)

    // 지도
    static let mapLand = Color(rgb: 0xE3D9CB)
    static let mapSea = Color(rgb: 0xF5EFE6)
    static let mapLandDark = Color(rgb: 0x3C3934)
    static let mapSeaDark = Color(rgb: 0x1C1B19)

    // 옅은 강조 면·컨트롤 홈
    /// 시안 값 0xF1F4FB 는 위에 올린 textSecondary 가 4.47:1 이라 4.5:1 을 넘도록 한 단계 밝혔다.
    static let navyTint = Color(rgb: 0xF3F5FC)
    static let navyTintDark = Color(rgb: 0x272830)
    static let creamTrack = Color(rgb: 0xEFE8DD)
    static let charcoalTrack = Color(rgb: 0x2A2926)

    // 종교 비율 막대. 다크 값 중 이슬람·힌두교·민족 종교·미상은 시안에 없어
    // 시안에 있는 4색의 명도 변화에 맞춰 정했다.
    static let religionChristianity = navy
    static let religionChristianityDark = navyLight
    static let religionNonReligious = Color(rgb: 0xBDB5AA)
    static let religionNonReligiousDark = Color(rgb: 0x827D75)
    static let religionBuddhism = Color(rgb: 0xEAC27D)
    static let religionBuddhismDark = Color(rgb: 0xD9B06A)
    static let religionOther = Color(rgb: 0xCDBFE3)
    static let religionOtherDark = Color(rgb: 0x9F92BD)
    static let religionIslam = Color(rgb: 0x7FB2A4)
    static let religionIslamDark = Color(rgb: 0x6A9A8D)
    static let religionHinduism = Color(rgb: 0xE39C7B)
    static let religionHinduismDark = Color(rgb: 0xCB8667)
    static let religionEthnic = Color(rgb: 0xB99B86)
    static let religionEthnicDark = Color(rgb: 0x9A7F6C)
    static let religionUnknown = Color(rgb: 0xE6DED2)
    static let religionUnknownDark = Color(rgb: 0x5E5A54)

    // Status
    static let greenSubtle = Color(rgb: 0xE3F7EF)
    static let greenSubtleDark = Color(rgb: 0x10352A)
    static let greenLight = Color(rgb: 0x3ED9A3)
    static let green = Color(rgb: 0x0F7A55)

    static let amberSubtle = Color(rgb: 0xFFF3DC)
    static let amberSubtleDark = Color(rgb: 0x3A2A0E)
    static let amberLight = Color(rgb: 0xFFB84D)
    static let amber = Color(rgb: 0xA35C00)

    static let redSubtle = Color(rgb: 0xFDE8E7)
    static let redSubtleDark = Color(rgb: 0x3A1614)
    static let redLight = Color(rgb: 0xFF6B62)
    static let red = Color(rgb: 0xC41E17)

    static let black = Color(rgb: 0x000000)
}

// MARK: - 2단계: 시맨틱 토큰 (Semantic)

/// 역할 기반 색상 토큰.
///
/// 값 타입이므로 테마별 인스턴스를 만들어 `Theme`에 주입할 수 있다.
public struct ColorTokens {
    public init(
        background: Color,
        backgroundElevated: Color,
        surface: Color,
        surfacePressed: Color,
        surfaceMuted: Color,
        textPrimary: Color,
        textSecondary: Color,
        textTertiary: Color,
        textDisabled: Color,
        border: Color,
        borderStrong: Color,
        separator: Color,
        accent: Color,
        accentPressed: Color,
        accentSubtle: Color,
        accentFill: Color,
        accentFillPressed: Color,
        accentFillDisabled: Color,
        onAccent: Color,
        onAccentSecondary: Color,
        success: Color,
        successSubtle: Color,
        warning: Color,
        warningSubtle: Color,
        danger: Color,
        dangerSubtle: Color,
        info: Color,
        infoSubtle: Color,
        onStatus: Color,
        prayerNumber: Color,
        prayerNumberBackground: Color,
        mapLand: Color,
        mapSea: Color,
        accentTint: Color,
        controlTrack: Color,
        religionChristianity: Color,
        religionIslam: Color,
        religionBuddhism: Color,
        religionHinduism: Color,
        religionEthnic: Color,
        religionNonReligious: Color,
        religionOther: Color,
        religionUnknown: Color,
        overlay: Color,
        controlKnob: Color
    ) {
        self.background = background
        self.backgroundElevated = backgroundElevated
        self.surface = surface
        self.surfacePressed = surfacePressed
        self.surfaceMuted = surfaceMuted
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.textTertiary = textTertiary
        self.textDisabled = textDisabled
        self.border = border
        self.borderStrong = borderStrong
        self.separator = separator
        self.accent = accent
        self.accentPressed = accentPressed
        self.accentSubtle = accentSubtle
        self.accentFill = accentFill
        self.accentFillPressed = accentFillPressed
        self.accentFillDisabled = accentFillDisabled
        self.onAccent = onAccent
        self.onAccentSecondary = onAccentSecondary
        self.success = success
        self.successSubtle = successSubtle
        self.warning = warning
        self.warningSubtle = warningSubtle
        self.danger = danger
        self.dangerSubtle = dangerSubtle
        self.info = info
        self.infoSubtle = infoSubtle
        self.onStatus = onStatus
        self.prayerNumber = prayerNumber
        self.prayerNumberBackground = prayerNumberBackground
        self.mapLand = mapLand
        self.mapSea = mapSea
        self.accentTint = accentTint
        self.controlTrack = controlTrack
        self.religionChristianity = religionChristianity
        self.religionIslam = religionIslam
        self.religionBuddhism = religionBuddhism
        self.religionHinduism = religionHinduism
        self.religionEthnic = religionEthnic
        self.religionNonReligious = religionNonReligious
        self.religionOther = religionOther
        self.religionUnknown = religionUnknown
        self.overlay = overlay
        self.controlKnob = controlKnob
    }

    // Surface
    public var background: Color
    public var backgroundElevated: Color
    public var surface: Color
    public var surfacePressed: Color
    /// 비활성/보조 영역 배경.
    public var surfaceMuted: Color

    // Content
    public var textPrimary: Color
    public var textSecondary: Color
    public var textTertiary: Color
    public var textDisabled: Color

    // Line
    public var border: Color
    public var borderStrong: Color
    public var separator: Color

    /// Interactive
    /// 강조 글자·아이콘(기획서의 accentText). 글자 버튼, 아이콘, 포커스 테두리, 진행 표시에 쓴다.
    public var accent: Color
    /// 강조 글자를 눌렀을 때.
    public var accentPressed: Color
    /// 강조 글자 뒤에 까는 옅은 바탕(배지 등).
    public var accentSubtle: Color
    /// 강조 바탕(기획서의 accentFill). 주 버튼, 선택된 칩, 켜진 체크박스처럼 위에 글자가 올라가는 면에 쓴다.
    ///
    /// 다크 모드에서는 글자용 강조색(`accent`)보다 어둡다. 밝은 면 위에 어두운 글자를 두는 대신
    /// 어두운 남색 면 위에 밝은 글자를 둔다.
    public var accentFill: Color
    public var accentFillPressed: Color
    public var accentFillDisabled: Color
    /// 강조 바탕(`accentFill`) 위 글자.
    public var onAccent: Color
    /// 강조 바탕 위 보조 글자(라벨, 부분/전체 같은 작은 글자 포함). 라이트에서 3.9:1 이다.
    ///
    /// AA(4.5:1)에 못 미치지만, 흰 글자와 위계를 나누려고 이 토큰만 3.5:1 기준으로 검사한다(`ColorTokenContrastPairs`).
    public var onAccentSecondary: Color

    // Status
    public var success: Color
    public var successSubtle: Color
    public var warning: Color
    public var warningSubtle: Color
    public var danger: Color
    public var dangerSubtle: Color
    public var info: Color
    public var infoSubtle: Color

    /// 상태 색(`success`·`warning`·`danger`·`info`)을 바탕으로 깐 면 위의 글자. 배너가 쓴다.
    ///
    /// 다크 모드의 상태 색은 밝으므로 그 위 글자는 어둡게 뒤집힌다.
    public var onStatus: Color

    /// App
    /// 기도제목 번호 글자.
    public var prayerNumber: Color
    /// 기도제목 번호 바탕.
    public var prayerNumberBackground: Color
    /// 지도 이미지의 땅(배경 레이어 틴트).
    public var mapLand: Color
    /// 지도 이미지의 바다.
    public var mapSea: Color
    /// 흰 카드 위에서도 보이는 옅은 강조 면(고정한 나라 행, 안내 박스).
    ///
    /// `accent` 글자는 이 위에서 4.4:1 이라 큰 글자에만 쓴다.
    public var accentTint: Color
    /// 세그먼트 컨트롤과 진행 막대의 홈.
    public var controlTrack: Color

    // Religion
    /// 종교 비율 막대와 범례의 칸 색. 글자가 아니므로 대비 검사 대상이 아니다.
    public var religionChristianity: Color
    public var religionIslam: Color
    public var religionBuddhism: Color
    public var religionHinduism: Color
    public var religionEthnic: Color
    public var religionNonReligious: Color
    public var religionOther: Color
    public var religionUnknown: Color

    /// Etc
    public var overlay: Color
    /// 컨트롤 손잡이처럼 라이트/다크 모두 동일하게 유지되는 색.
    public var controlKnob: Color
}

public extension ColorTokens {
    /// 라이트/다크를 동시에 지원하는 기본 토큰 세트.
    static let standard = ColorTokens(
        background: Color(light: ColorPalette.cream, dark: ColorPalette.charcoal),
        backgroundElevated: Color(light: ColorPalette.white, dark: ColorPalette.charcoalCard),
        surface: Color(light: ColorPalette.white, dark: ColorPalette.charcoalCard),
        surfacePressed: Color(light: ColorPalette.creamPressed, dark: ColorPalette.charcoalPressed),
        surfaceMuted: Color(light: ColorPalette.creamMuted, dark: ColorPalette.charcoalPressed),

        textPrimary: Color(light: ColorPalette.ink, dark: ColorPalette.paper),
        textSecondary: Color(light: ColorPalette.inkSecondary, dark: ColorPalette.paperSecondary),
        textTertiary: Color(light: ColorPalette.inkTertiary, dark: ColorPalette.paperTertiary),
        textDisabled: Color(light: ColorPalette.warmGrayDisabled, dark: ColorPalette.charcoalDisabled),

        border: Color(light: ColorPalette.creamBorder, dark: ColorPalette.charcoalBorder),
        borderStrong: Color(light: ColorPalette.warmGray, dark: ColorPalette.charcoalBorderStrong),
        separator: Color(light: ColorPalette.creamLine, dark: ColorPalette.charcoalLine),

        accent: Color(light: ColorPalette.navy, dark: ColorPalette.navyLight),
        accentPressed: Color(light: ColorPalette.navyPressed, dark: ColorPalette.navyLightPressed),
        accentSubtle: Color(light: ColorPalette.navySubtle, dark: ColorPalette.navyDeepSubtle),
        accentFill: Color(light: ColorPalette.navy, dark: ColorPalette.navyDeep),
        accentFillPressed: Color(light: ColorPalette.navyPressed, dark: ColorPalette.navyDeepPressed),
        accentFillDisabled: Color(light: ColorPalette.navyDisabled, dark: ColorPalette.navyDeepDisabled),
        onAccent: Color(light: ColorPalette.white, dark: ColorPalette.paperOnFill),
        onAccentSecondary: Color(light: ColorPalette.navyOnFillSecondary, dark: ColorPalette.navyDeepOnFillSecondary),

        success: Color(light: ColorPalette.green, dark: ColorPalette.greenLight),
        successSubtle: Color(light: ColorPalette.greenSubtle, dark: ColorPalette.greenSubtleDark),
        warning: Color(light: ColorPalette.amber, dark: ColorPalette.amberLight),
        warningSubtle: Color(light: ColorPalette.amberSubtle, dark: ColorPalette.amberSubtleDark),
        danger: Color(light: ColorPalette.red, dark: ColorPalette.redLight),
        dangerSubtle: Color(light: ColorPalette.redSubtle, dark: ColorPalette.redSubtleDark),
        info: Color(light: ColorPalette.navy, dark: ColorPalette.navyLight),
        infoSubtle: Color(light: ColorPalette.navySubtle, dark: ColorPalette.navyDeepSubtle),
        onStatus: Color(light: ColorPalette.white, dark: ColorPalette.charcoal),

        prayerNumber: Color(light: ColorPalette.prayerNumber, dark: ColorPalette.prayerNumberDark),
        prayerNumberBackground: Color(
            light: ColorPalette.prayerNumberBackground,
            dark: ColorPalette.prayerNumberBackgroundDark
        ),
        mapLand: Color(light: ColorPalette.mapLand, dark: ColorPalette.mapLandDark),
        mapSea: Color(light: ColorPalette.mapSea, dark: ColorPalette.mapSeaDark),
        accentTint: Color(light: ColorPalette.navyTint, dark: ColorPalette.navyTintDark),
        controlTrack: Color(light: ColorPalette.creamTrack, dark: ColorPalette.charcoalTrack),

        religionChristianity: Color(light: ColorPalette.religionChristianity, dark: ColorPalette.religionChristianityDark),
        religionIslam: Color(light: ColorPalette.religionIslam, dark: ColorPalette.religionIslamDark),
        religionBuddhism: Color(light: ColorPalette.religionBuddhism, dark: ColorPalette.religionBuddhismDark),
        religionHinduism: Color(light: ColorPalette.religionHinduism, dark: ColorPalette.religionHinduismDark),
        religionEthnic: Color(light: ColorPalette.religionEthnic, dark: ColorPalette.religionEthnicDark),
        religionNonReligious: Color(light: ColorPalette.religionNonReligious, dark: ColorPalette.religionNonReligiousDark),
        religionOther: Color(light: ColorPalette.religionOther, dark: ColorPalette.religionOtherDark),
        religionUnknown: Color(light: ColorPalette.religionUnknown, dark: ColorPalette.religionUnknownDark),

        overlay: Color(
            light: ColorPalette.black.opacity(0.4),
            dark: ColorPalette.black.opacity(0.6)
        ),
        controlKnob: ColorPalette.white
    )
}
