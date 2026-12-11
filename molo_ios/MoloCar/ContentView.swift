import SwiftUI
import WebKit
import UIKit

/// 承载重建版车控页面的容器：加载 App 内置的 index.html（离线可用）。
/// 通过 moloExport 通道把页面里的诊断日志交给原生分享面板，避免 WKWebView 里 blob 下载失效。
struct ContentView: View {
    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.035, blue: 0.043).ignoresSafeArea()
            WebContainer()
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

struct WebContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.userContentController.add(context.coordinator, name: "moloExport")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.navigationDelegate = context.coordinator

        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        #endif

        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            webView.loadHTMLString(
                "<h1 style='color:#fff;font-family:-apple-system;padding:24px'>index.html 未打包进 Bundle</h1>",
                baseURL: nil)
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        func webView(_ webView: WKWebView,
                     decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(.allow)
        }

        /// 页面调用：window.webkit.messageHandlers.moloExport.postMessage(text)
        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.name == "moloExport", let text = message.body as? String else { return }
            let name = "molo-diagnostic-\(Int(Date().timeIntervalSince1970)).txt"
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
            try? text.data(using: .utf8)?.write(to: url)
            DispatchQueue.main.async {
                guard let scene = UIApplication.shared.connectedScenes
                        .compactMap({ $0 as? UIWindowScene }).first,
                      let root = scene.keyWindow?.rootViewController else { return }
                var top = root
                while let presented = top.presentedViewController { top = presented }
                let share = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                if let pop = share.popoverPresentationController {
                    pop.sourceView = top.view
                    pop.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
                }
                top.present(share, animated: true)
            }
        }
    }
}