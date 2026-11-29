//
//  AppGateView.swift
//  AllEnds
//

import DesignSystem
import Domain
import SwiftUI

/// 앱 전체를 덮는 화면. 바탕이 불투명해 아래 화면을 가리고, VoiceOver 도 이 화면 안에 머문다.
///
/// 강제 업데이트는 App Store 열기만, 막는 공지는 자세히(링크가 있을 때)만 둔다. 둘은 닫을 수 없다.
/// 권장 업데이트는 업데이트·나중에, 일반 공지는 자세히·닫기를 둔다.
struct AppGateView: View {
    let gate: AppGate
    /// 닫기·나중에. 닫을 수 있는 화면에서만 보인다.
    let onDismiss: () -> Void

    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let content {
            VStack(spacing: theme.spacing(\.xl)) {
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
                        title(content)
                        Text(content.message)
                            .appText(\.bodyLarge, color: \.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, Layout.topInset)
                    .appReadableWidth()
                    .appScreenPadding()
                }
                .scrollBounceBehavior(.basedOnSize)

                actions(content)
                    .appReadableWidth()
                    .appScreenPadding()
                    .padding(.bottom, theme.spacing(\.lg))
            }
            .appScreenBackground()
            .accessibilityAddTraits(.isModal)
        }
    }

    @ViewBuilder
    private func title(_ content: Content) -> some View {
        let text = Text(content.title).accessibilityAddTraits(.isHeader)
        // 공지 제목은 미리 모르는 글자라 글자를 줄인 세리프로 그리지 않는다(기획서 서체 규칙).
        if content.isServerText {
            text.appText(\.titleSmall, color: \.textPrimary)
        } else {
            text.appText(\.titleLarge, color: \.textPrimary)
        }
    }

    private func actions(_ content: Content) -> some View {
        VStack(spacing: theme.spacing(\.sm)) {
            if let primary = content.primary {
                Button(primary.title) { openURL(primary.url) }
                    .buttonStyle(.appPrimary)
            }
            if let dismissTitle = content.dismissTitle {
                Button(dismissTitle, action: onDismiss)
                    .buttonStyle(.appSecondary)
            }
        }
    }

    private var content: Content? {
        switch gate {
        case .none:
            nil
        case let .requiredUpdate(policy):
            Content(
                title: String(localized: "업데이트가 필요해요", bundle: .localizedMain),
                message: String(localized: "계속 쓰려면 최신 버전으로 업데이트해 주세요.", bundle: .localizedMain),
                isServerText: false,
                primary: Content.Action(title: String(localized: "App Store 열기", bundle: .localizedMain), url: policy.storeURL),
                dismissTitle: nil
            )
        case let .blockingNotice(notice):
            Content(notice: notice, isDismissible: false)
        case let .recommendedUpdate(policy):
            Content(
                title: String(localized: "새 버전이 나왔어요", bundle: .localizedMain),
                message: String(localized: "최신 버전으로 업데이트해 보세요.", bundle: .localizedMain),
                isServerText: false,
                primary: Content.Action(title: String(localized: "업데이트", bundle: .localizedMain), url: policy.storeURL),
                dismissTitle: String(localized: "나중에", bundle: .localizedMain)
            )
        case let .notice(notice):
            Content(notice: notice, isDismissible: true)
        }
    }
}

/// 화면 하나에 보일 글과 버튼.
private struct Content {
    struct Action {
        let title: String
        let url: URL
    }

    let title: String
    let message: String
    /// 서버가 준 글(공지)인지. 제목 서체가 달라진다.
    let isServerText: Bool
    /// App Store·자세히. 링크가 없으면 두지 않는다.
    let primary: Action?
    /// 닫기·나중에. `nil` 이면 닫을 수 없다.
    let dismissTitle: String?
}

private extension Content {
    init(notice: Notice, isDismissible: Bool) {
        self.init(
            title: notice.title,
            message: notice.body,
            isServerText: true,
            primary: notice.url.map { Action(title: String(localized: "자세히", bundle: .localizedMain), url: $0) },
            dismissTitle: isDismissible ? String(localized: "닫기", bundle: .localizedMain) : nil
        )
    }
}

private enum Layout {
    static let topInset: CGFloat = 96
}
