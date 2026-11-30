//
//  M49SubregionName.swift
//  CountryProfile
//

/// 서버가 주는 유엔 M49 하위 지역 키(`m49Subregion`, 예: `eastern_asia`)를 화면 문구로 바꾼다.
nonisolated enum M49SubregionName {
    /// 모르는 키면 받은 그대로 쓴다.
    static func display(_ subregion: String) -> String {
        switch subregion {
        case "northern_africa": String(localized: "북아프리카", bundle: .localizedModule)
        case "eastern_africa": String(localized: "동아프리카", bundle: .localizedModule)
        case "middle_africa": String(localized: "중앙아프리카", bundle: .localizedModule)
        case "southern_africa": String(localized: "남아프리카", bundle: .localizedModule)
        case "western_africa": String(localized: "서아프리카", bundle: .localizedModule)
        case "caribbean": String(localized: "카리브", bundle: .localizedModule)
        case "central_america": String(localized: "중앙아메리카", bundle: .localizedModule)
        case "south_america": String(localized: "남아메리카", bundle: .localizedModule)
        case "northern_america": String(localized: "북아메리카", bundle: .localizedModule)
        case "central_asia": String(localized: "중앙아시아", bundle: .localizedModule)
        case "eastern_asia": String(localized: "동아시아", bundle: .localizedModule)
        case "south_eastern_asia": String(localized: "동남아시아", bundle: .localizedModule)
        case "southern_asia": String(localized: "남아시아", bundle: .localizedModule)
        case "western_asia": String(localized: "서아시아", bundle: .localizedModule)
        case "eastern_europe": String(localized: "동유럽", bundle: .localizedModule)
        case "northern_europe": String(localized: "북유럽", bundle: .localizedModule)
        case "southern_europe": String(localized: "남유럽", bundle: .localizedModule)
        case "western_europe": String(localized: "서유럽", bundle: .localizedModule)
        case "australia_and_new_zealand": String(localized: "오스트레일리아·뉴질랜드", bundle: .localizedModule)
        case "melanesia": String(localized: "멜라네시아", bundle: .localizedModule)
        case "micronesia": String(localized: "미크로네시아", bundle: .localizedModule)
        case "polynesia": String(localized: "폴리네시아", bundle: .localizedModule)
        default: subregion
        }
    }
}
