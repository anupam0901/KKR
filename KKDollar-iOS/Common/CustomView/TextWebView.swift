//
//  TextWebView.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 23/4/25.
//

import SwiftUI
import WebKit

struct TextWebView: UIViewRepresentable {
    let htmlString: String
    @Binding var height: CGFloat
    @Environment(\.colorScheme) var colorScheme
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false // No inner scroll
        webView.isOpaque = false
        webView.backgroundColor = .clear
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        webView.loadHTMLString(wrapHTML(htmlString), baseURL: nil)
    }
    
    func wrapHTML(_ content: String) -> String {
        let textcolor = colorScheme == .dark ? "#FFFFFF" : "#000000"
        return """
        <html>
          <head><meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
          <style>
            body { font-family: -apple-system; padding: 0; margin: 0; color: \(textcolor); }
            img { max-width: 100%; height: auto; display: block; }
         </style>
        </head>
          <body>
            \(content)
          </body>
        </html>
        """
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
            var parent: TextWebView

            init(_ parent: TextWebView) {
                self.parent = parent
            }

            func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
                webView.evaluateJavaScript("document.body.scrollHeight") { result, _ in
                    if let height = result as? CGFloat {
                        DispatchQueue.main.async {
                            self.parent.height = height
                        }
                    }
                }
            }
        }
}
