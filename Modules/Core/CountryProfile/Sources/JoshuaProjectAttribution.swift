//
//  JoshuaProjectAttribution.swift
//  CountryProfile
//

import Foundation

/// Joshua Project 데이터 표기("Data provided by Joshua Project · …"). 링크가 걸린 문구다.
public enum JoshuaProjectAttribution {
    /// - Parameter suffix: 표기 뒤에 붙일 문구(예: " · 모든 수치는 추정치입니다").
    public static func text(suffix: String) -> AttributedString {
        var link = AttributedString(String(localized: "Joshua Project", bundle: .localizedModule))
        link.link = ExternalLink.joshuaProject
        let prefix = AttributedString(String(localized: "Data provided by ", bundle: .localizedModule))
        return prefix + link + AttributedString(suffix)
    }
}
