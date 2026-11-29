//
//  IndexBar.swift
//  World
//

import DesignSystem
import SwiftUI

/// 목록 오른쪽 초성 색인. 해당 섹션이 있으면 강조색, 없으면 흐린 색이고 누를 수 없다.
///
/// 칸이 모자라면 `IndexBarItem.items(keys:available:capacity:)` 가 접은 점이 키 사이에 온다.
/// 점을 누르면 그 사이에 접힌 키로 간다.
///
/// VoiceOver 에서는 색인 전체가 조절 요소 하나다(UIKit 표 색인과 같다). 위아래로 쓸면 접힘과 상관없이
/// 섹션이 있는 키를 차례로 오가며 그 섹션으로 간다.
struct IndexBar: View {
    let items: [IndexBarItem]
    /// 섹션이 있는 키. 색인 순서다.
    let reachableKeys: [String]
    let onSelect: (String) -> Void

    @Environment(\.theme) private var theme
    /// VoiceOver 로 마지막에 고른 키.
    @State private var selectedKey: String?

    var body: some View {
        let available = Set(reachableKeys)
        VStack(spacing: WorldListLayout.indexSpacing) {
            ForEach(items) { item in
                switch item {
                case let .key(key):
                    keyButton(key, isAvailable: available.contains(key))
                case let .fold(key):
                    foldButton(key)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "색인", bundle: .localizedModule))
        .accessibilityValue(selectedKey ?? "")
        .accessibilityAdjustableAction { direction in
            let forward: Bool
            switch direction {
            case .increment: forward = true
            case .decrement: forward = false
            @unknown default: return
            }
            guard let key = Self.adjacentKey(to: selectedKey, in: reachableKeys, forward: forward) else { return }
            select(key)
        }
    }

    /// VoiceOver 조절로 옮겨 갈 키. 고른 키가 없거나 목록에 없으면 첫 키, 끝에서 더 가면 `nil` 이다.
    nonisolated static func adjacentKey(to current: String?, in keys: [String], forward: Bool) -> String? {
        guard let current, let index = keys.firstIndex(of: current) else { return keys.first }
        let next = forward ? index + 1 : index - 1
        return keys.indices.contains(next) ? keys[next] : nil
    }

    private func select(_ key: String) {
        selectedKey = key
        onSelect(key)
    }

    private func keyButton(_ key: String, isAvailable: Bool) -> some View {
        Button {
            select(key)
        } label: {
            Text(key)
                .appText(\.caption)
                .fontWeight(.bold)
                .foregroundStyle(isAvailable ? theme.colors.accent : theme.colors.textDisabled)
                .frame(width: Layout.width, height: WorldListLayout.indexKeyHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isAvailable)
    }

    private func foldButton(_ key: String) -> some View {
        Button {
            select(key)
        } label: {
            Circle()
                .fill(theme.colors.accent)
                .frame(width: Layout.dotSize, height: Layout.dotSize)
                .frame(width: Layout.width, height: WorldListLayout.indexKeyHeight)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private enum Layout {
    static let width: CGFloat = 24
    static let dotSize: CGFloat = 4
}

#Preview {
    HStack {
        IndexBar(items: IndexKey.koreanKeys.map(IndexBarItem.key), reachableKeys: ["ㄱ", "ㅁ"]) { _ in }
        IndexBar(
            items: IndexBarItem.items(keys: IndexKey.latinKeys, available: Set(IndexKey.latinKeys), capacity: 11),
            reachableKeys: IndexKey.latinKeys
        ) { _ in }
    }
    .appPreview()
}
