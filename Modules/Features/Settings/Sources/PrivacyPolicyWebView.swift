//
//  PrivacyPolicyWebView.swift
//  Settings
//

import SwiftUI
import WebKit

/// 처리방침 페이지를 보이는 `WKWebView`. 링크 판단과 실패 분류는 `WebLinkPolicy`·`WebLoadFailure` 에 맡긴다.
///
/// 쿠키·캐시를 기기에 남기지 않도록 비영속 데이터 저장소를 쓴다.
/// 가장자리 스와이프가 내비게이션 pop 과 겹치지 않게 앞뒤 이동 제스처는 끈 채(기본값) 둔다.
struct PrivacyPolicyWebView: UIViewRepresentable {
    enum PageState: Equatable {
        case loading
        case loaded
        case failed(WebLoadFailure)
    }

    let url: URL
    let allowedHost: String
    /// 바뀔 때만 다시 불러온다. `updateUIView` 는 상태가 바뀔 때마다 불리기 때문이다.
    let reloadToken: Int
    let onStateChange: (PageState) -> Void
    let openExternally: (URL) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        // 불러오기 전 흰 화면이 번쩍이지 않게 투명으로 두고 SwiftUI 배경을 비춘다.
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        context.coordinator.lastReloadToken = reloadToken
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        let coordinator = context.coordinator
        coordinator.parent = self
        guard coordinator.lastReloadToken != reloadToken else { return }
        coordinator.lastReloadToken = reloadToken
        // 사용자가 시작한 새 시도에도 프로세스 종료를 한 번은 회복하게 한다.
        coordinator.resetTerminationRecovery()
        webView.load(URLRequest(url: url))
    }

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: PrivacyPolicyWebView
        var lastReloadToken = 0
        /// 프로세스 종료 뒤 다시 불러오는 중인지. 다 불러오면 풀어서 다음 종료도 한 번은 회복한다.
        private var isRecoveringFromTermination = false

        init(parent: PrivacyPolicyWebView) {
            self.parent = parent
        }

        func resetTerminationRecovery() {
            isRecoveringFromTermination = false
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void
        ) {
            // 서브프레임·리소스 요청은 페이지가 스스로 고른 것이라 그대로 둔다.
            guard let url = navigationAction.request.url,
                  navigationAction.targetFrame?.isMainFrame ?? true
            else {
                decisionHandler(.allow)
                return
            }
            switch WebLinkPolicy.decision(for: url, allowedHost: parent.allowedHost) {
            case .openExternally:
                decisionHandler(.cancel)
                parent.openExternally(url)
            case .allow where navigationAction.targetFrame == nil:
                // `target="_blank"`·`window.open` 은 새 창을 원하지만 uiDelegate 가 없어 무시된다.
                // 탭해도 아무 일이 없지 않도록 같은 웹뷰에서 연다.
                decisionHandler(.cancel)
                webView.load(navigationAction.request)
            case .allow:
                decisionHandler(.allow)
            }
        }

        /// 메모리 압박으로 WebContent 프로세스가 회수되면 화면이 비고 다른 콜백이 오지 않는다.
        /// 한 번은 처음 주소로 다시 불러오고, 다 불러오기 전에 또 회수되면 종료·재시도가 반복되지 않게 실패 화면으로 넘긴다.
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            guard !isRecoveringFromTermination else {
                parent.onStateChange(.failed(.failed))
                return
            }
            isRecoveringFromTermination = true
            webView.load(URLRequest(url: parent.url))
        }

        func webView(
            _: WKWebView,
            decidePolicyFor navigationResponse: WKNavigationResponse,
            decisionHandler: @escaping @MainActor @Sendable (WKNavigationResponsePolicy) -> Void
        ) {
            guard navigationResponse.isForMainFrame,
                  let response = navigationResponse.response as? HTTPURLResponse,
                  let failure = WebLoadFailure.classify(statusCode: response.statusCode)
            else {
                decisionHandler(.allow)
                return
            }
            decisionHandler(.cancel)
            parent.onStateChange(.failed(failure))
        }

        func webView(_: WKWebView, didStartProvisionalNavigation _: WKNavigation?) {
            parent.onStateChange(.loading)
        }

        func webView(_: WKWebView, didFinish _: WKNavigation?) {
            isRecoveringFromTermination = false
            parent.onStateChange(.loaded)
        }

        func webView(_: WKWebView, didFailProvisionalNavigation _: WKNavigation?, withError error: any Error) {
            report(error)
        }

        func webView(_: WKWebView, didFail _: WKNavigation?, withError error: any Error) {
            report(error)
        }

        /// 새 탐색이 이전 탐색을 끊은 취소는 `classify` 가 nil 을 돌려주므로 화면을 바꾸지 않는다.
        private func report(_ error: any Error) {
            guard let failure = WebLoadFailure.classify(error) else { return }
            parent.onStateChange(.failed(failure))
        }
    }
}
