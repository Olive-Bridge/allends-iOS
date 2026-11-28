//
//  WorldView.swift
//  World
//

import DesignSystem
import SwiftUI

/// World 의 첫 화면. 스캐폴드가 만든 자리표시 화면이다.
public struct WorldView: View {
    public init() {}

    public var body: some View {
        AppStatusView.empty(title: String(localized: "세계", bundle: .module))
    }
}
