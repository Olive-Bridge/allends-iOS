//
//  IndexBarOverlay.swift
//  World
//

import SwiftUI

/// 목록 오른쪽에 색인을 겹친다. 색인은 목록 제목 행 아래에서 시작해 스크롤을 따라 올라간다.
///
/// 스크롤마다 바뀌는 시작 위치를 이 모디파이어가 가지므로, 스크롤해도 `WorldView` 본문은 다시 계산되지 않는다.
/// 시작 위치 아래에 키가 다 들어가지 않으면(라틴 26자가 첫 화면에서 탭 바를 넘는 경우 등) 키를 점으로 접고,
/// 스크롤해 자리가 생기면 다시 편다.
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
                GeometryReader { geometry in
                    let top = max(Layout.minimumTop, listTop)
                    IndexBar(
                        items: IndexBarItem.items(
                            keys: keys,
                            available: availableKeys,
                            capacity: Self.capacity(height: geometry.size.height - top - Layout.bottomMargin)
                        ),
                        reachableKeys: keys.filter(availableKeys.contains),
                        onSelect: onSelect
                    )
                    .padding(.trailing, WorldListLayout.indexTrailing)
                    .padding(.top, top)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
    }

    /// `height` 안에 들어가는 칸 수.
    nonisolated static func capacity(height: CGFloat) -> Int {
        let slot = WorldListLayout.indexKeyHeight + WorldListLayout.indexSpacing
        return max(0, Int(((height + WorldListLayout.indexSpacing) / slot).rounded(.down)))
    }

    /// 목록 제목 행이 자기 위치를 잴 좌표 공간.
    static let space = "WorldList"
}

private enum Layout {
    /// 머리 영역이 화면 밖으로 나간 뒤 색인의 위 여백.
    static let minimumTop: CGFloat = 8
    /// 색인 아래 끝과 목록 아래 끝(탭 바 위) 사이 여백.
    static let bottomMargin: CGFloat = 8
}
