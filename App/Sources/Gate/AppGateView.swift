//
//  AppGateView.swift
//  AllEnds
//

import DesignSystem
import Domain
import SwiftUI

/// 업데이트·공지 화면. 가운데 카드로 띄우고 나머지는 반투명하게 어둡게 해 아래 화면이 비쳐 보이게 한다.
/// 어두운 곳을 눌러도 닫히지 않고 아래로 넘어가지도 않는다. VoiceOver 는 이 화면 안에 머문다.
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
            ZStack {
                // 아래 화면을 누르지 못하게 터치를 받는다. 실수로 닫지 않게(닫은 공지는 다시 뜨지 않는다) 눌러도 닫지 않는다.
                theme.colors.overlay
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .accessibilityHidden(true)

                VStack(spacing: theme.spacing(\.xl)) {
                    // 짧으면 글 높이만큼, 길면 남은 높이 안에서 스크롤한다.
                    ViewThatFits(in: .vertical) {
                        texts(content)
                        ScrollView {
                            texts(content)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    }
                    actions(content)
                }
                .appCard(padding: \.xl, radius: \.xl, showsBorder: false, shadow: \.modal)
                .frame(maxWidth: theme.metrics.formMaxWidth)
                .appScreenPadding()
                .padding(.vertical, theme.spacing(\.xl))
            }
            .accessibilityAddTraits(.isModal)
        }
    }

    private func texts(_ content: Content) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing(\.md)) {
            title(content)
            Text(content.message)
                .appText(\.bodyLarge, color: \.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
