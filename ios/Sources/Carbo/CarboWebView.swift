import SwiftUI
import UIKit
import WebKit

/// Écran unique : la page Carbo (app/src/main/assets/index.html, la même que l'appli Android)
/// avec le pont `window.CarboNative` vers les alarmes et le stockage.
struct CarboWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        context.coordinator.makeWebView()
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        private let store = PageStore(backing: UserDefaults.standard)
        private weak var web: WKWebView?
        private var foreground: NSObjectProtocol?

        func makeWebView() -> WKWebView {
            let config = WKWebViewConfiguration()
            let ucc = config.userContentController
            ucc.add(WeakHandler(self), name: BridgeScript.handlerName)
            ucc.addUserScript(WKUserScript(source: BridgeScript.make(stored: store.all(), notificationsAllowed: true),
                                           injectionTime: .atDocumentStart, forMainFrameOnly: true))
            if let compat = Bundle.main.url(forResource: "compat", withExtension: "js"),
               let source = try? String(contentsOf: compat, encoding: .utf8) {
                ucc.addUserScript(WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
            }

            let web = WKWebView(frame: .zero, configuration: config)
            web.navigationDelegate = self
            web.isOpaque = false
            web.backgroundColor = .systemBackground
            web.scrollView.backgroundColor = .systemBackground
            web.scrollView.contentInsetAdjustmentBehavior = .automatic
            self.web = web

            if let page = Bundle.main.url(forResource: "index", withExtension: "html") {
                web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
            }

            foreground = NotificationCenter.default.addObserver(
                forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
            ) { [weak self] _ in self?.refreshPermission() }

            Alarms.shared.requestPermission { [weak self] _ in self?.refreshPermission() }
            return web
        }

        deinit {
            if let foreground { NotificationCenter.default.removeObserver(foreground) }
        }

        private func refreshPermission() {
            Alarms.shared.isAllowed { [weak self] ok in
                self?.web?.evaluateJavaScript(BridgeScript.permissionUpdate(allowed: ok))
            }
        }

        func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let cmd = BridgeCommand(body: message.body) else { return }
            switch cmd {
            case let .schedule(id, at, title, text):
                Alarms.shared.schedule(id: id, at: at, title: title, text: text)
            case let .cancel(id):
                Alarms.shared.cancel(id: id)
            case let .save(key, value):
                store.save(key: key, value: value)
            case .openSettings:
                Alarms.shared.openSettings()
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            refreshPermission()
        }

        /// La page reste dans l'appli ; tout autre lien s'ouvre dans Safari.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url else { return decisionHandler(.cancel) }
            if url.isFileURL || url.scheme == "about" {
                decisionHandler(.allow)
            } else if action.targetFrame?.isMainFrame ?? true {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}

/// WKUserContentController garde une référence forte sur son gestionnaire de messages.
private final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ target: WKScriptMessageHandler) { self.target = target }
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        target?.userContentController(ucc, didReceive: message)
    }
}
