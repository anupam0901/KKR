//
//  EventDetail.swift
//  KKDollar-iOS
//
//  Created by lyborey on 11/8/23.
//
// MARK: removed progress bar on top as it was creating problem to load the DG game
import SwiftUI
import WebKit

struct CustomWebView: View {
    var title: String
    var urlString: String
    var action: () -> Void = {}
    var cancelAction: () -> Void = {}
    var updateLink: ((String) -> Void)?
    @State var showAlert1: Bool = false
    @Environment(\.presentationMode) var presentationMode
//    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    
    @State private var webView: WebView?
    var body: some View {
        ZStack(alignment: .top) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            if let webView = webView {
                webView
                    .background(Color.gray)
                    .ignoresSafeArea(.all, edges: .bottom)
                    .disableSwipeBack()
            }
        }
        .onAppear {
            webView = WebView(urlString: urlString, updateLink: updateLink)
            UserDataManager.shared.clearWebViewCache()
        }
        .onDisappear {
            CustomLoader.hide()
        }
        .fullScreenCover(isPresented: $showAlert1) {
            CustomAlertView(isShowView: $showAlert1, isWebView: true,
                            title: .constant(mobileNotice.localizable),
                            subTitle: .constant(mobileExitGameMsg.localizable),
                            confirmButtonTitle: mobileContinuePlaying.localizable,
                            cancelButtonTitle: mobileReturnToLobby.localizable,
                            content: EmptyView(), onClickConfirm: {
                
            },
                            onClickCancel: {
                cancelAction()
                webView = nil // Forcefully clear the WebView instance
                presentationMode.wrappedValue.dismiss()
            })
        }
        
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: title) {
            showAlert1 = true
            action()
        })
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - WebView
struct WebView: UIViewRepresentable {
    
    let urlString: String
    var updateLink: ((String) -> Void)?
    // Make a coordinator to co-ordinate with WKWebView's default delegate functions
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func getConfig () -> WKWebViewConfiguration {
        
        let config = WKWebViewConfiguration()
        let preference = WKPreferences()
        preference.minimumFontSize = 0
        preference.javaScriptCanOpenWindowsAutomatically = true
        config.preferences = preference

        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = .all
        config.allowsPictureInPictureMediaPlayback = true
        config.applicationNameForUserAgent = "ipad"
        let jSString = """
            var meta = document.createElement('meta');
            meta.setAttribute('name', 'viewport');
            meta.setAttribute('content', 'width=device-width');
            document.getElementsByTagName('head')[0].appendChild(meta);
            <meta name='viewport' content='width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=no'>
        """
        let script = WKUserScript(source: jSString, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.addUserScript(script)
        return config
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: CGRect.zero, configuration: getConfig())
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.isScrollEnabled = true
        
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        webView.configuration.defaultWebpagePreferences = preferences
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if let url = URL(string: urlString) {
            DispatchQueue.main.async {
                webView.load(URLRequest(url: url))
            }
        }
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        
        init(_ uiWebView: WebView) {
            self.parent = uiWebView
        }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            CustomLoader.show(autoHide: true)
            print("didStartProvisionalNavigation")
        }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            CustomLoader.hide()
            print("didFinish")
          }
        // This function is essential for intercepting every navigation in the webview
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            // Suppose you don't want your user to go a restricted site
            // Here you can get many information about new url from 'navigationAction.request.description'
            if let url = navigationAction.request.url?.absoluteString {
                if url.contains("gotoactive://ProxyCenter") {
                    parent.updateLink?(url)
                    decisionHandler(.cancel)
                } else if url.contains("gotoactive://VIP") {
                    parent.updateLink?(url)
                    decisionHandler(.cancel)
                } else if url.contains("BankCard") {
                    parent.updateLink?(url)
                    decisionHandler(.cancel)
                } else if url.contains("gotoactive://login") {
                    parent.updateLink?(url)
                    decisionHandler(.cancel)
                } else {
                    // This allows the navigation
                    decisionHandler(.allow)
                }
            }
        }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            CustomLoader.hide()
        }
    }
}
