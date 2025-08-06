//
//  TelegramBotView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 21/10/24.
//

import SwiftUI

struct TelegramBotView: View {
    @Binding var isShowTelegramBot: Bool
    let telegramList: [TelegramBotModel]?
    @AppStorage("isBlur") var isBlur: Bool = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    isShowTelegramBot = false
                    isBlur = false
                }
            VStack(alignment: .leading, spacing: 16) {
                CustomText(mobilePleaseSelectTelegramBot.localizable, textColor: .main, font: .interBold(size: 18))
                VStack(spacing: 0) {
                    if let telegramList {
                        ForEach(telegramList.indices, id: \.self) { i in
                            Button {
                                if let link = telegramList[i].botPath, !link.isValidEmail() {
                                    if let link = telegramList[i].botPath, let appURL = URL(string: link) {
                                        if UIApplication.shared.canOpenURL(appURL) {
                                            if #available(iOS 10.0, *) {
                                                UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                                            } else {
                                                UIApplication.shared.openURL(appURL)
                                            }
                                            isShowTelegramBot = false
                                            isBlur = false
                                        } else {
                                            Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                        }
                                    } else {
                                        Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                    }
                                }
                            } label: {
                                VStack(spacing: 0) {
                                    HStack {
                                        CustomText(telegramList[i].botName ?? "")
                                        Spacer()
                                        Image(.arrowRight)
                                    }
                                    .padding(.vertical, 16)
                                    if i < telegramList.count-1 {
                                        Divider()
                                    }
                                }
                            }
                        }
                    }
                }
                CustomButton(title: mobileCancel.localizable, isOutline: true, font: .interBold(size: 16), bgColor: .btnBG) {
                    isShowTelegramBot = false
                    isBlur = false
                }
            }
            .padding(16)
            .background(Color.commonBg2)
            .cornerRadius(16)
            .padding(16)
        }
        .background(TransparentView())
        .onAppear {
            isBlur = true
        }
    }
}
