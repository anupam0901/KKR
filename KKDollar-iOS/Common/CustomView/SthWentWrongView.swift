//
//  SthWentWrongView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 27/8/24.
//

import UIKit
import SwiftUI

public class SthWentWrongView {
    static let shared = SthWentWrongView()
    private var retryAction: (() -> Void)?
    
    private let backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.commonBg
        return view
    }()
    
    private let backgroundImage: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.clear
        return view
    }()
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .commonText
        label.textAlignment = .center
        label.font = UIFont(name: "Inter-Bold", size: 24)
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.textColor = .commonText
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont(name: "Inter-Regular", size: 16)
        return label
    }()
    
    private let secondMessageLabel: UILabel = {
        let label = UILabel()
        label.textColor = .commonText
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont(name: "Inter-Regular", size: 16)
        return label
    }()
    
    private let button: UIButton = {
        let button = UIButton()
        button.backgroundColor = .main
        button.sizeToFit()
        button.layer.cornerRadius = Dimens.cornerRadius
        return button
    }()
    
    @objc func onTapTryAgain() {
        UIView.animate(withDuration: 0.1, animations: {
                    self.button.backgroundColor = UIColor.white // Set the splash color
                }, completion: { (_: Bool) in
                    // Change it back to the original color after the animation completes
                    UIView.animate(withDuration: 0.1) {
                        self.button.backgroundColor = .main // Set the original color
                    }
                })
        if Reachability.isConnectedToNetwork() {
            hide()
            retryAction?()
        }
    }
    
    func show(retryAction: (() -> Void)? = nil) {
        self.retryAction = retryAction
        var tryAgain = ""
        var sthWentWrong = ""
        var oops = ""
        var secondMsg = ""
        if !Configuration.isLanguageKey {
            let lang = UserPreference.shared.getSystemLanguage()
                if lang == "zh_CN" || lang == "zh-Hans" || lang == "zh-Hant-IN" || lang == "zh" {
                    tryAgain = "再试一次"
                    sthWentWrong = "出了点问题。"
                    oops = "哎呀"
                    secondMsg = "出了些问题\n请检查您的互联网设置 然后再试一次"
                } else if lang == "km" || lang == "km-KH" {
                    tryAgain = "ព្យាយាមម្តងទៀត"
                    sthWentWrong = "មានអ្វីមួយខុសប្រក្រតី។"
                    oops = "អូ"
                    secondMsg = "មាន​អ្វីមួយ​មិន​ប្រក្រតី\nសូមពិនិត្យមើលការកំណត់អ៊ីនធឺណិតរបស់អ្នក និងព្យាយាមម្តងទៀត"
                } else {
                    tryAgain = "Try Again"
                    sthWentWrong = "Something went Wrong"
                    oops = "Oops"
                    secondMsg = "Please check your internet settings and try again"
                }
        } else {
            tryAgain = mobileTryAgain.localizable
            sthWentWrong = mobileSomethingWentWrong.localizable
            oops = mobileOops.localizable
            secondMsg = mobilePleaseCheckYourInternetSettings.localizable
        }
        AlertMessage.shared.isAlertPresented = true
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                let windows = windowScene.windows
                if let window = windows.first(where: { $0.isKeyWindow }) {
//                    window.overrideUserInterfaceStyle = self.isDarkMode ? .dark : .light
                    window.addSubview(self.backgroundView)
                    self.backgroundView.addSubview(self.containerView)
                    
                    self.backgroundImage.image = UIImage(resource: .newHomeBackground)
                    self.backgroundView.addSubview(self.backgroundImage)
                    
                    self.titleLabel.text = oops
                    self.button.setTitle(tryAgain, for: .normal)
                    self.containerView.addSubview(self.titleLabel)
                    
                    self.messageLabel.text = sthWentWrong
                    self.containerView.addSubview(self.messageLabel)
                    
                    self.imageView.image = UIImage(resource: .sthWentWrongImg)
                    self.containerView.addSubview(self.imageView)
                    
                    self.secondMessageLabel.text = secondMsg
                    self.containerView.addSubview(self.secondMessageLabel)
                    
                    self.button.addTarget(self, action: #selector(self.onTapTryAgain), for: .touchUpInside)
                    self.containerView.addSubview(self.button)
                    
                    self.backgroundView.translatesAutoresizingMaskIntoConstraints = false
                    self.backgroundImage.translatesAutoresizingMaskIntoConstraints = false
                    self.containerView.translatesAutoresizingMaskIntoConstraints = false
                    self.imageView.translatesAutoresizingMaskIntoConstraints = false
                    self.titleLabel.translatesAutoresizingMaskIntoConstraints = false
                    self.messageLabel.translatesAutoresizingMaskIntoConstraints = false
                    self.secondMessageLabel.translatesAutoresizingMaskIntoConstraints = false
                    self.button.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        self.backgroundView.topAnchor.constraint(equalTo: window.topAnchor),
                        self.backgroundView.rightAnchor.constraint(equalTo: window.rightAnchor),
                        self.backgroundView.leftAnchor.constraint(equalTo: window.leftAnchor),
                        self.backgroundView.bottomAnchor.constraint(equalTo: window.bottomAnchor),
                        
                        self.backgroundImage.topAnchor.constraint(equalTo: self.backgroundView.topAnchor),
                        self.backgroundImage.rightAnchor.constraint(equalTo: self.backgroundView.rightAnchor),
                        self.backgroundImage.leftAnchor.constraint(equalTo: self.backgroundView.leftAnchor),
                        self.backgroundImage.bottomAnchor.constraint(equalTo: self.backgroundView.bottomAnchor),
                        
                        self.containerView.centerXAnchor.constraint(equalTo: self.backgroundView.centerXAnchor),
                        self.containerView.centerYAnchor.constraint(equalTo: self.backgroundView.centerYAnchor),
                        self.containerView.widthAnchor.constraint(lessThanOrEqualToConstant: UIScreen.main.bounds.width * 0.9),
                        
                        self.imageView.topAnchor.constraint(equalTo: self.containerView.topAnchor),
                        self.imageView.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor),
                        self.imageView.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor),
                        
                        self.titleLabel.topAnchor.constraint(equalTo: self.imageView.bottomAnchor, constant: 10),
                        self.titleLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 15),
                        self.titleLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -15),
                        
                        self.messageLabel.topAnchor.constraint(equalTo: self.titleLabel.bottomAnchor, constant: 5),
                        self.messageLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 15),
                        self.messageLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -15),
                        
                        self.secondMessageLabel.topAnchor.constraint(equalTo: self.messageLabel.bottomAnchor, constant: 5),
                        self.secondMessageLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 15),
                        self.secondMessageLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -15),
                        
                        self.button.topAnchor.constraint(equalTo: self.secondMessageLabel.bottomAnchor, constant: 20),
                        self.button.bottomAnchor.constraint(equalTo: self.containerView.bottomAnchor, constant: -15),
                        self.button.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor),
                        self.button.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor),
                        self.button.heightAnchor.constraint(equalToConstant: 45)
                    ])
                }
            }
        }
    }

    func hide() {
        DispatchQueue.main.async {
            UIView.animate(withDuration: 0.5, animations: {
                self.backgroundView.removeFromSuperview()
                AlertMessage.shared.isAlertPresented = false
            })
        }
    }
}

//struct NoConnectionViewSwiftUI: View {
//    @AppStorage("isConnect") private var isConnect: Bool = Reachability.isConnectedToNetwork()
//    var body: some View {
//        if !isConnect {
//            VStack(spacing: 10) {
//                Image("no-connection")
//                    .resizable()
//                    .frame(width: 70, height: 70)
//                if ConfigurationDataManager.shared.isLanguageKey {
//                    TextSwiftUI(title: "mobileNoInternetConnection".localizable, size: .medium, color: .commonText, weight: .bold)
//                    TextSwiftUI(title: "mobilePleaseCheckYourInternetSettings".localizable, color: .commonText)
//                    CustomButton(text: "mobileTryAgain".localizable, backgroundColor: .mainColor, width: 150, height: 45) {
//                        if Reachability.isConnectedToNetwork() {
//                            isConnect = true
//                        } else {
//                            isConnect = false
//                        }
//                    }
//                } else {
//                    let lang = UserPreference.shared.getDisplayLanguage()
//                    if lang.isEmpty  == false {
//                        if lang == "zh_CN" || lang == "zh-Hans" || lang == "zh-Hant-IN" || lang == "zh" {
//                            TextSwiftUI(title: "没有网络连接", size: .medium, color: .commonText, weight: .bold)
//                            TextSwiftUI(title: "请检查您的互联网设置", color: .commonText)
//                            CustomButton(text: "再试一次", backgroundColor: .mainColor, width: 150, height: 45) {
//                                if Reachability.isConnectedToNetwork() {
//                                    isConnect = true
//                                } else {
//                                    isConnect = false
//                                }
//                            }
//                        } else if lang == "km" || lang == "km-KH" {
//                            TextSwiftUI(title: "គ្មានការភ្ជាប់អ៊ីនធឺណិត", size: .medium, color: .commonText, weight: .bold)
//                            TextSwiftUI(title: "សូមពិនិត្យមើលការកំណត់អ៊ីនធឺណិតរបស់អ្នក", color: .commonText)
//                            CustomButton(text: "ព្យាយាមម្តងទៀត", backgroundColor: .mainColor, width: 150, height: 45) {
//                                if Reachability.isConnectedToNetwork() {
//                                    isConnect = true
//                                } else {
//                                    isConnect = false
//                                }
//                            }
//                        } else {
//                            TextSwiftUI(title: "No Internet Connection", size: .medium, color: .commonText, weight: .bold)
//                            TextSwiftUI(title: "Please check your internet settings", color: .commonText)
//                            CustomButton(text: "Try again", backgroundColor: .mainColor, width: 150, height: 45) {
//                                if Reachability.isConnectedToNetwork() {
//                                    isConnect = true
//                                } else {
//                                    isConnect = false
//                                }
//                            }
//                        }
//                    }
//                }
//            }.background(Color.commonBackground)
//        }
//    }
//}
