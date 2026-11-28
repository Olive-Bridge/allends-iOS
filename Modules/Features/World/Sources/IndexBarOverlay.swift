//
//  IndexBarOverlay.swift
//  World
//

import SwiftUI

/// 목록 오른쪽에 색인을 겹친다. 색인은 목록 제목 행 아래에서 시작해 스크롤을 따라 올라간다.
///
/// 스크롤마다 바뀌는 시작 위치를 이 모디파이어가 가지므로, 스크롤해도 `WorldView` 본문은 다시 계산되지 않는다.
struct IndexBarOverlay: ViewModifier {
    let keys: [String]
    let availableKeys: Set<String>
    let onSelect: (String) -> Void

    @State private var listTop: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .coordinateSpace(.named(Self.space))
            .onPreferenceChange(ListTopPreferenceKey.self) { listTop = $0 }
            .overlay(alignment: .topTrailing) {
                IndexBar(keys: keys, availableKeys: availableKeys, onSelect: onSelect)
                    .padding(.trailing, WorldListLayout.indexTrailing)
                    .padding(.top, max(Layout.minimumTop, listTop))
            }
    }

    /// 목록 제목 행이 자기 위치를 잴 좌표 공간.
    static let space = "WorldList"
}

private enum Layout {
    /// 머리 영역이 화면 밖으로 나간 뒤 색인의 위 여백.
    static let minimumTop: CGFloat = 8
}
