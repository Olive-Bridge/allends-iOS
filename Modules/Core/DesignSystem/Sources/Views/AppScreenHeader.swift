//
//  AppScreenHeader.swift
//  DesignSystem
//

import SwiftUI

/// 탭 첫 화면 맨 위의 제목. 작은 강조 줄(eyebrow) 아래 큰 제목을 둔다.
///
/// 강조 줄이 아직 없으면(불러오는 중) 같은 높이의 빈 줄로 자리를 지켜, 불러온 뒤 제목이 밀리지 않게 한다.
public struct AppScreenHeader: View {
    /// - Parameters:
    ///   - eyebrow: 제목 위의 작은 줄. `nil` 이면 자리만 비워 둔다.
    ///   - title: 화면 제목. VoiceOver 에 머리글로 알린다.
    public init(eyebrow: String?, title: String) {
        self.eyebrow = eyebrow
        self.title = title
    }

    private let eyebrow: String?
    private let title: String

    @Environment(\.theme) private var theme

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.xxs)) {
            // 빈 줄도 한 줄 높이를 갖도록 공백 문자로 그린다.
            Text(eyebrow ?? " ")
                .appText(\.eyebrow, color: \.accent)
                .accessibilityHidden(eyebrow == nil)
            Text(title)
                .appText(\.display, color: \.textPrimary)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: 24) {
        AppScreenHeader(eyebrow: "197개 나라를 위한 기도", title: "세계 현황")
        AppScreenHeader(eyebrow: nil, title: "불러오는 중")
    }
    .appPreview()
}
