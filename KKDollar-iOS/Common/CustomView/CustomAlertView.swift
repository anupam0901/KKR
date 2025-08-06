//
//  CustomAlertView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 20/09/24.
//

import SwiftUI

struct CustomAlertView<Content: View>: View {
    @Binding var isShowView: Bool
    var isWebView: Bool
    @AppStorage("isBlur") var isBlur: Bool = false
    @Binding var title: String
    @Binding var subTitle: String
    var isFromLcukyWheel: Bool = false
    @State var confirmButtonTitle: String = mobileConfirm.localizable
    @State var cancelButtonTitle: String = mobileCancel.localizable
    let content: Content
    var onClickConfirm: () -> Void
    var onClickCancel: () -> Void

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
                if isFromLcukyWheel {
                    content
                }
                HStack {
                    if cancelButtonTitle.count > 0 {
                        CustomButton(title: cancelButtonTitle, isOutline: true, font: .interBold(size: 16), bgColor: .white) {
                            withAnimation {
                               isBlur = false
                                isShowView = false
                            }
                            onClickCancel()
                        }
                    }
                    Spacer()
                    if confirmButtonTitle.count > 0 {
                        CustomButton(title: confirmButtonTitle, font: .interBold(size: 16)) {
                            withAnimation {
                                   isBlur = false
                                isShowView = false
                            }
                            onClickConfirm()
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
        .onAppear {
            if !isWebView {
                self.isBlur = true
            }
        }
        .onDisappear {
            if isWebView {
                self.isBlur = false
            }
        }
    }
}

struct CustomAlertView1: View {
    @EnvironmentObject var alertManager: GlobalAlertManager
    @AppStorage("isBlur") var isBlur: Bool = false
    @AppStorage("isCheckedForPrompt") var isCheckedForPrompt: Bool = false
    @State private var contentHeight: CGFloat = 0
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                if !alertManager.title.isEmpty {
                    HStack {
                        CustomText(alertManager.title, textColor: .main, font: .interBold(size: 18))
                        Spacer()
                        if alertManager.haveCrossBtn {
                            Button {
                                DispatchQueue.main.async {
                                    withAnimation {
                                        isBlur = false
                                        alertManager.hideAlert()
                                        alertManager.onCancel?()
                                    }
                                }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .resizable()
                                    .foregroundStyle(Color.gray)
                                    .frame(width: 30, height: 30)
                            }
                        }
                    }
                    .padding(.bottom, 12)
                }
                if let anncouncement = alertManager.anncounement {
                    Divider()
                        .padding(.bottom, 12)
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading) {
                            if let title = anncouncement.title {
                                Text(title)
                                    .font(.interBold(size: 16))
                            }
                            if let content = anncouncement.content {
                                TextWebView(htmlString: content, height: $contentHeight)
                                    .frame(height: contentHeight)
                            }
                        }
                    }
                    .frame(maxHeight: 350)
                }
                if !alertManager.subTitle.isEmpty {
                    CustomText(alertManager.subTitle, font: .interRegular(size: 16))
                }
                if alertManager.alertType == .prompMessage {
                    HStack {
                        Spacer()
                        HStack {
                            Button(action: {
                                isCheckedForPrompt.toggle()
                            }, label: {
                                HStack {
                                    Image(isCheckedForPrompt ? .checked : .checkBox)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                }
                            })
                            Text(mobileDontPromptAgain.localizable)
                                .font(.interRegular(size: 14))
                                .foregroundColor(Color.commonText)
                        }
                    }
                        .padding(.bottom, 12)
                }

                HStack(spacing: 10) {
                    if !alertManager.cancelButtonTitle.isEmpty {
                        CustomButton(
                            title: alertManager.cancelButtonTitle,
                            isOutline: true,
                            font: .interBold(size: 16),
                            bgColor: .white
                        ) {
                            withAnimation {
                                isBlur = false
                                alertManager.hideAlert()
                            }
                            alertManager.onCancel?()
                        }
                    }
                    
                    if !alertManager.confirmButtonTitle.isEmpty {
                        CustomButton(
                            title: alertManager.confirmButtonTitle,
                            font: .interBold(size: 16)
                        ) {
                            withAnimation {
                                isBlur = false
                                alertManager.hideAlert()
                            }
                            alertManager.onConfirm?()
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
        .onAppear {
            isBlur = true
        }
        .onDisappear {
            isBlur = false
        }
    }
}
struct ViewHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
