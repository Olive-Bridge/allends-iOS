//
//  M49SubregionName.swift
//  CountryProfile
//

/// 서버가 주는 유엔 M49 하위 지역 영문 이름(`m49Subregion`)을 화면 문구로 바꾼다.
nonisolated enum M49SubregionName {
    /// 모르는 이름이면 받은 그대로 쓴다.
    static func display(_ subregion: String) -> String {
        switch subregion {
        case "Northern Africa": String(localized: "북아프리카", bundle: .module)
        case "Sub-Saharan Africa": String(localized: "사하라 이남 아프리카", bundle: .module)
        case "Eastern Africa": String(localized: "동아프리카", bundle: .module)
        case "Middle Africa": String(localized: "중앙아프리카", bundle: .module)
        case "Southern Africa": String(localized: "남아프리카", bundle: .module)
        case "Western Africa": String(localized: "서아프리카", bundle: .module)
        case "Latin America and the Caribbean": String(localized: "라틴아메리카·카리브", bundle: .module)
        case "Caribbean": String(localized: "카리브", bundle: .module)
        case "Central America": String(localized: "중앙아메리카", bundle: .module)
        case "South America": String(localized: "남아메리카", bundle: .module)
        case "Northern America": String(localized: "북아메리카", bundle: .module)
        case "Central Asia": String(localized: "중앙아시아", bundle: .module)
        case "Eastern Asia": String(localized: "동아시아", bundle: .module)
        case "South-eastern Asia": String(localized: "동남아시아", bundle: .module)
        case "Southern Asia": String(localized: "남아시아", bundle: .module)
        case "Western Asia": String(localized: "서아시아", bundle: .module)
        case "Eastern Europe": String(localized: "동유럽", bundle: .module)
        case "Northern Europe": String(localized: "북유럽", bundle: .module)
        case "Southern Europe": String(localized: "남유럽", bundle: .module)
        case "Western Europe": String(localized: "서유럽", bundle: .module)
        case "Australia and New Zealand": String(localized: "오스트레일리아·뉴질랜드", bundle: .module)
        case "Melanesia": String(localized: "멜라네시아", bundle: .module)
        case "Micronesia": String(localized: "미크로네시아", bundle: .module)
        case "Polynesia": String(localized: "폴리네시아", bundle: .module)
        default: subregion
        }
    }
}
