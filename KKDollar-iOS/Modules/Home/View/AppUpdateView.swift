//
//  AppUpdateView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 18/12/24.
//

import SwiftUI

struct AppUpdateView: View {
    @Binding var isPresented: Bool
    @Binding var isLoadMainApp: Bool
    @State var appUpdateData: AppUpdateModel?

    @State private var isBlurred = true // To toggle blur effect
    @AppStorage("isBlur") var isBlur: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    @State private var strUpdateTitle: String = mobileAppUpdateTitle.localizable
    @State private var strUpdateSubtitle: String = mobileAppUpdateSubtitle.localizable
    @State private var strUpdateNow: String = mobileAppUpdateNow.localizable
    @State private var strUpdateLater: String = mobileAppUpdateLater.localizable
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        ZStack(alignment: .top) {
//            Color.commonBg
            Color.clear
                .edgesIgnoringSafeArea(.all)
            VStack(spacing: 20) {
              
                Spacer()
                CustomText(strUpdateSubtitle,
                           textColor: .commonText,
                           font: .interBold(size: 18))
                .multilineTextAlignment(.center)
                
                HStack(spacing: 20) {
                    if appUpdateData?.isForceUpdate == true {
                        CustomButton(title: strUpdateNow, font: .interBold(size: 14)) {
                            print("Confirm pressed")
                            openURLInBrowser()
                        }
                    } else {
                        CustomButton(title: strUpdateLater, isOutline: false, font: .interBold(size: 14), bgColor: Color(hex: "CBCBCB")) {
                            print("Cancel pressed")
                            isBlur = false
                            isPresented = false
                            isLoadMainApp = true
                        }
                        
                        CustomButton(title: strUpdateNow, font: .interBold(size: 14)) {
                            print("Confirm pressed")
                            openURLInBrowser()
                        }
                    }
                }
                .padding(.bottom, 12)
            }
            .frame(width: UIScreen.screenWidth * 0.8, height: UIScreen.screenHeight * 0.7)
            .padding()
            .background(
                ZStack(alignment: .top) {
                  
                    Image("AppUpdateBg")
                        .resizable()
                    //                    .scaledToFit()
                        .cornerRadius(10)
                        .frame(width: UIScreen.screenWidth * 0.9, height: UIScreen.screenHeight * 0.5)
                    
                    CustomText(strUpdateTitle,
                               textColor: .white,
                               font: .interBold(size: 20))
                    .multilineTextAlignment(.center)
                    .padding(.top, 21)
                    .clipped()
                }
            )
            .padding(.horizontal, 20)
//            .shadow(radius: 10)
//            .frame(width: UIScreen.screenWidth * 0.9, height: UIScreen.screenHeight * 0.6)
        }
        .background(!isDarkMode ? Color(hex: "F8F8F8") : Color(hex: "171A2A"))
        .onAppear {
            isBlur = true
            if let data = UserDataManager.shared.readLocalisationFile() {
                if let strTitle = data[mobileAppUpdateTitle] {
                    strUpdateTitle = strTitle
                }
                if let strSubTitle = data[mobileAppUpdateSubtitle] {
                    strUpdateSubtitle = strSubTitle
                }
                if let strNow = data[mobileAppUpdateNow] {
                    strUpdateNow = strNow
                }
                if let strLater = data[mobileAppUpdateLater] {
                    strUpdateLater = strLater
                }
            }
        }
    }
    
    func openURLInBrowser() {
        let urlString: String = appUpdateData?.downloadUrl ?? ""
        if urlString.count > 0,
            let url = URL(string: urlString) {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                print("Invalid URl")
            }
        }
    }
}
