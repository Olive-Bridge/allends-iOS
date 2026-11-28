//
//  CountrySummary+Sample.swift
//  Domain
//

/// 서버 데이터의 대역이다. 기능 단계에서 지운다.
public extension CountrySummary {
    /// 디자인 시안 `World` 대지의 34개국. 하위 지역은 화면이 쓰지 않아 비워 둔다.
    static let samples: [CountrySummary] = sampleRows.map {
        CountrySummary(iso2: $0.iso2, m49Region: $0.continent.rawValue, m49Subregion: "")
    }

    /// 처음 고정해 둔 나라. 시안 `World` 대지의 값이다.
    static let samplePinnedISO2s = ["MM", "SO"]

    private static let sampleRows: [(iso2: String, continent: Continent)] = [
        ("GH", .africa), ("GR", .europe), ("NG", .africa), ("NP", .asia), ("NE", .africa),
        ("KR", .asia), ("DE", .europe), ("LA", .asia), ("RU", .europe), ("MR", .africa),
        ("MN", .asia), ("MM", .asia), ("BD", .asia), ("VN", .asia), ("KP", .asia),
        ("BR", .americas), ("SO", .africa), ("SD", .africa), ("AF", .asia), ("HT", .americas),
        ("AL", .europe), ("YE", .asia), ("IN", .asia), ("JP", .asia), ("CN", .asia),
        ("TD", .africa), ("KH", .asia), ("TH", .asia), ("TN", .africa), ("PK", .asia),
        ("PG", .oceania), ("FR", .europe), ("FJ", .oceania), ("HU", .europe),
    ]
}
