//
//  PrivacyPolicyView.swift
//  Settings
//

import DesignSystem
import Domain
import SwiftUI

/// 개인정보 처리방침을 앱 안에서 보이는 화면. 설정 탭 스택에 push 된다.
///
/// 앱 언어를 `?lang=` 로 붙여 연다. 같은 호스트 링크(언어 바꾸기·지원 페이지)는 안에서,
/// 그 밖의 링크(다른 서비스의 처리방침·메일)는 시스템이 연다.
public struct PrivacyPolicyView: View {
    public init(language: AppLanguage) {
        url = PrivacyPolicyLink.url(language: language)
    }

    private let url: URL?
    @Environment(\.theme) private var theme

    public var body: some View {
        ZStack {
            theme.colors.background.ignoresSafeArea()
            if let url {
                PrivacyPolicyPage(url: url)
            } else {
                // 상수 주소라 실제로는 오지 않는 경로다. 다시 시도해도 같은 결과라 화면만 둔다.
                AppStatusView.error {}
            }
        }
        .navigationTitle(String(localized: "개인정보 처리방침", bundle: .localizedModule))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// 웹뷰와 그 위의 로딩·오프라인·오류 상태 화면.
private struct PrivacyPolicyPage: View {
    let url: URL

    @State private var state: PrivacyPolicyWebView.PageState = .loading
    @State private var reloadToken = 0
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            PrivacyPolicyWebView(
                url: url,
                allowedHost: PrivacyPolicyLink.allowedHost,
                reloadToken: reloadToken,
                onStateChange: { state = $0 },
                openExternally: { openURL($0) }
            )
            .opacity(isFailed ? 0 : 1)
            PrivacyPolicyStatusOverlay(state: state, retry: retry)
        }
    }

    private var isFailed: Bool {
        if case .failed = state {
            return true
        }
        return false
    }

    private func retry() {
        state = .loading
        reloadToken += 1
    }
}

/// 상태에 따른 덮개. 불러온 뒤에는 아무것도 덮지 않는다.
private struct PrivacyPolicyStatusOverlay: View {
    let state: PrivacyPolicyWebView.PageState
    let retry: () -> Void

    var body: some View {
        switch state {
        case .loading:
            AppLoadingView()
        case .loaded:
            EmptyView()
        case .failed(.offline):
            AppStatusView.offline(retry: retry)
        case .failed(.failed):
            AppStatusView.error(retry: retry)
        }
    }
}
