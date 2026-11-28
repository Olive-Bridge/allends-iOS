//
//  ExternalLink.swift
//  CountryProfile
//

import Foundation

/// 화면에서 여는 외부 주소. 세계 탭과 설정도 같은 값을 쓴다.
public nonisolated enum ExternalLink {
    /// Joshua Project 데이터 표기 링크.
    public static let joshuaProject = URL(string: Address.joshuaProject)
    /// 미전도 기준 출처.
    static let joshuaProjectDefinitions = URL(string: Address.joshuaProjectDefinitions)

    private enum Address {
        static let joshuaProject = "https://joshuaproject.net"
        static let joshuaProjectDefinitions = "https://joshuaproject.net/help/definitions"
    }
}
