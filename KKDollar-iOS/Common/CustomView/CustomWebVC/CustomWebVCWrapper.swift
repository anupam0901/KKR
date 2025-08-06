//
//  CustomWebVCWrapper.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 11/11/24.
//

import SwiftUI

struct WebViewVcWrapper: UIViewControllerRepresentable {

    var titleGame: String
    var urlString: String
    var isLandscape: Bool = false
    var isWmGame: Bool
    var gameContentType: String = ""
    var onDismiss: (() -> Void)?
 
    func makeUIViewController(context: Context) -> WebViewController {
        let vc = WebViewController()
        vc.gameTitle = titleGame
        vc.urlString = urlString
        vc.gameContentType = gameContentType
        vc.allowLandscape = isLandscape
        vc.onDismiss = onDismiss
        vc.shouldDisableBackButton = isWmGame
        return vc
    }

    func updateUIViewController(_ uiViewController: WebViewController, context: Context) {
        // Update the view controller if needed
    }
}

struct SwiftUIAlertView: View {
    var title: String = mobileNotice.localizable
    var subTitle: String = mobileExitGameMsg.localizable
    var cancelButtonTitle: String = mobileReturnToLobby.localizable
    var confirmButtonTitle: String = mobileContinuePlaying.localizable
    
    @State var disableConfirmButton: Bool = false
    @State var remainingTime: Int = 0
    
    @State var timerText: String = ""
    var onDismiss: (() -> Void)?
    var onOkayTap: (() -> Void)?
    var onCancelTap: (() -> Void)?
    @State var timer: Timer?
    @State var isTimerFinish: Bool = false
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            VStack(alignment: .leading) {
                if title.count > 0 {
                    CustomText(title, textColor: .main, font: .interBold(size: 18))
                        .padding(.bottom, 12)
                }
                if subTitle.count > 0 {
                    CustomText(subTitle, font: .interRegular(size: 16))
                }
                HStack {
                    if cancelButtonTitle.count > 0 {
                        let title = isTimerFinish ? cancelButtonTitle : "\(cancelButtonTitle) \(timerText)"
                        CustomButton(title: title, isOutline: true, font: .interBold(size: 14), bgColor: .white, 
                                     isDisabled: !isTimerFinish,
                                     isFromWebView: true) {
                            onCancelTap?()
                        }.id(Configuration.remainingTime)
                    }
                    Spacer()
                    if confirmButtonTitle.count > 0 {
                        CustomButton(title: confirmButtonTitle, font: .interBold(size: 16)) {
                            onOkayTap?()
                        }
                    }
                }
                .padding(.top, 10)
            }
            .padding(16)
            .background(Color.cardBg)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.3), radius: 5)
            .padding(30)
        }
        .background(TransparentView())
//        .onChange(of: Configuration.isWmGame) {_ in
//            startCountdown()
//        }
        .onAppear {
            if remainingTime > 0 {
                timerText = "(\(remainingTime)s)"
                isTimerFinish = false
                startCountdown()
                print("Button disable Start timer", remainingTime)
            } else {
                isTimerFinish = true
                print("Button Enable, Timer already finished", remainingTime)
            }
        }
    }
       
    func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 1 {
                remainingTime -= 1
                timerText = "(\(remainingTime)s)"
                print("dfjkasjfhkasdhf", remainingTime)
            } else {
                timerText = ""
                self.stopCountdown()
                Configuration.isWmGame = false
            }
        }
    }

    func stopCountdown() {
        timer?.invalidate()
        isTimerFinish = true
        timer = nil
    }
}

@objc class SwiftUIAlertPresenter: NSObject {
    @objc static func presentAlert(
        on controller: UIViewController,
        disableConfirmButton: Bool,
        remainingTime: Int,
        onOkayTap: @escaping () -> Void,
        onCancelTap: @escaping () -> Void
    ) {
        let alertView = SwiftUIAlertView(
            disableConfirmButton: disableConfirmButton,
            remainingTime: remainingTime,
            onDismiss: { controller.dismiss(animated: true, completion: nil) },
            onOkayTap: onOkayTap,
            onCancelTap: onCancelTap
        )
        
        let hostingController = UIHostingController(rootView: alertView)
        hostingController.modalPresentationStyle = .overFullScreen
        hostingController.view.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        
        controller.present(hostingController, animated: true, completion: nil)
    }
}
