//
//  CountryDetailView.swift
//  World
//
//  push 흐름을 확인하기 위한 자리표시 화면. 기능 구현 때 기획서의 10개 항목 화면으로 바꾼다.
//

import DesignSystem
import SwiftUI

public struct CountryDetailView: View {
    private let iso2: String

    public init(iso2: String) {
        self.iso2 = iso2
    }

    public var body: some View {
        AppStatusView.empty(title: iso2)
    }
}
