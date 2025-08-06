//
//  NoInternetView.swift
//  InfoWebiOS
//
//  Created by lyborey on 27/12/23.
//

import UIKit
import SwiftUI

public class NoInternetView {
    static let shared = NoInternetView()
    private var retryAction: (() -> Void)?
    
    private let backgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.commonBg
        return view
    }()
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.commonBg
        view.layer.cornerRadius = 10
        return view
    }()
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.tintColor = .commonText
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .commonText
        label.textAlignment = .center
        label.font = UIFont.boldSystemFont(ofSize: 16)
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.textColor = .commonText
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 14)
        return label
    }()
    
    private let button: UIButton = {
        let button = UIButton()
        button.backgroundColor = .main
        button.sizeToFit()
        button.layer.cornerRadius = 5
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
                
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                let windows = windowScene.windows
                if let window = windows.first(where: { $0.isKeyWindow }) {
//                    window.overrideUserInterfaceStyle = self.isDarkMode ? .dark : .light
                    window.addSubview(self.backgroundView)
                    self.backgroundView.addSubview(self.containerView)
                    
                    self.titleLabel.text = "mobileNoInternetConnection".localizable
                    self.button.setTitle("mobileTryAgain".localizable, for: .normal)
                    self.containerView.addSubview(self.titleLabel)
                    
                    self.messageLabel.text = "mobilePleaseCheckYourInternetSettings".localizable
                    self.containerView.addSubview(self.messageLabel)
                    
                    if let image = UIImage(named: "SthWentWrongImg") {
                        self.imageView.image = image
                        self.containerView.addSubview(self.imageView)
                    }
                    
                    self.button.addTarget(self, action: #selector(self.onTapTryAgain), for: .touchUpInside)
                    self.containerView.addSubview(self.button)
                    
                    self.backgroundView.translatesAutoresizingMaskIntoConstraints = false
                    self.containerView.translatesAutoresizingMaskIntoConstraints = false
                    self.imageView.translatesAutoresizingMaskIntoConstraints = false
                    self.titleLabel.translatesAutoresizingMaskIntoConstraints = false
                    self.messageLabel.translatesAutoresizingMaskIntoConstraints = false
                    self.button.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        self.backgroundView.topAnchor.constraint(equalTo: window.topAnchor),
                        self.backgroundView.rightAnchor.constraint(equalTo: window.rightAnchor),
                        self.backgroundView.leftAnchor.constraint(equalTo: window.leftAnchor),
                        self.backgroundView.bottomAnchor.constraint(equalTo: window.bottomAnchor),
                        
                        self.containerView.centerXAnchor.constraint(equalTo: self.backgroundView.centerXAnchor),
                        self.containerView.centerYAnchor.constraint(equalTo: self.backgroundView.centerYAnchor),
                        self.containerView.widthAnchor.constraint(lessThanOrEqualToConstant: UIScreen.main.bounds.width * 0.9),
                        
                        self.imageView.topAnchor.constraint(equalTo: self.containerView.topAnchor, constant: 15),
                        self.imageView.centerXAnchor.constraint(equalTo: self.containerView.centerXAnchor),
                        self.imageView.widthAnchor.constraint(equalToConstant: 70),
                        self.imageView.heightAnchor.constraint(equalToConstant: 70),
                        
                        self.titleLabel.topAnchor.constraint(equalTo: self.imageView.bottomAnchor, constant: 10),
                        self.titleLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 15),
                        self.titleLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -15),
                        
                        self.messageLabel.topAnchor.constraint(equalTo: self.titleLabel.bottomAnchor, constant: 5),
                        self.messageLabel.leadingAnchor.constraint(equalTo: self.containerView.leadingAnchor, constant: 15),
                        self.messageLabel.trailingAnchor.constraint(equalTo: self.containerView.trailingAnchor, constant: -15),
                        
                        self.button.topAnchor.constraint(equalTo: self.messageLabel.bottomAnchor, constant: 20),
                        self.button.bottomAnchor.constraint(equalTo: self.containerView.bottomAnchor, constant: -15),
                        self.button.centerXAnchor.constraint(equalTo: self.containerView.centerXAnchor),
                        self.button.widthAnchor.constraint(equalToConstant: 150),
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
            })
        }
    }
}

struct NoConnectionViewSwiftUI: View {
    @AppStorage("isConnect") private var isConnect: Bool = Reachability.isConnectedToNetwork()
    @ObservedObject private var networkMonitor = NetworkMonitor.shared

    var body: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(.noInternetIc)
                .resizable()
                .frame(width: 200, height: 200)
            if Configuration.isLanguageKey {
                TextSwiftUI(title: mobileNoInternetConnection.localizable, size: 24, color: .main, weight: .bold)
                TextSwiftUI(title: mobilePleaseCheckYourInternetSettings.localizable, size: 16, color: .commonText)
                CustomButton(title: mobileTryAgain.localizable, isOutline: true, bgColor: .btnBG) {
                    networkMonitor.checkConnection()
                }
            } else {
                let lang = UserPreference.shared.getDisplayLanguage()
                if lang.isEmpty  == false {
                    if lang == "zh-CN" || lang == "zh-Hans" || lang == "zh-Hant-IN" || lang == "zh" {
                        TextSwiftUI(title: "没有网络连接", size: 24, color: .main, weight: .bold)
                        TextSwiftUI(title: "请检查您的互联网设置", size: 16, color: .commonText)
                        CustomButton(title: "再试一次", isOutline: true, bgColor: .btnBG) {
                            networkMonitor.checkConnection()
                        }
                    } else if lang == "km" || lang == "km-KH" {
                        TextSwiftUI(title: "គ្មានការភ្ជាប់អ៊ីនធឺណិត", size: 24, color: .main, weight: .bold)
                        TextSwiftUI(title: "សូមពិនិត្យមើលការកំណត់អ៊ីនធឺណិតរបស់អ្នក", size: 16, color: .commonText)
                        CustomButton(title: "ព្យាយាមម្តងទៀត", isOutline: true, bgColor: .btnBG) {
                            NetworkMonitor.shared.checkConnection()
                        }
                    } else {
                        TextSwiftUI(title: "No Internet Connection", size: 24, color: .main, weight: .bold)
                        TextSwiftUI(title: "Please check your internet settings", size: 16, color: .commonText)
                        CustomButton(title: "Try Again", isOutline: true, bgColor: .btnBG) {
                            networkMonitor.checkConnection()
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(16)
        .background(Color.commonBg)
    }
}
