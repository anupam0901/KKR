//
//  ThirdPartyGameView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 20/11/23.
//

import SwiftUI
import UniformTypeIdentifiers

struct ThirdPartyGameView: View {
    @EnvironmentObject var gameListVM: GameListViewModel
    @EnvironmentObject var userDataManager: UserDataManager
    @EnvironmentObject var memberViewModel: MemberViewModel
    
    var title: String
    var accountName: String
    var gamePlatformId: Int
    var walletId: Int
    @State var password: String = ""
    @State var lblPasswordError: String = ""
    
    @Environment(\.presentationMode) var presentationMode
    var body: some View {
        ZStack(alignment: .top) {
            Image("TPBackground")
                .resizable()
                .ignoresSafeArea()
                .frame(maxHeight: .infinity)
                .frame(maxWidth: .infinity)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    clickDonwloadBtn
                    accountTextField
                    passwordTextField
                    footerButton
                }
            }
            .padding(.bottom, 1)
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: title) {
            presentationMode.wrappedValue.dismiss()
        })
    }
    
    var clickDonwloadBtn: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .leading) {
                Image("TPHeaderBg")
                    .resizable()
                    .frame(height: 200)
                    .frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/)
                VStack(spacing: 10) {
                    Text("tp_access_requires_download_3rd_party_app".localizable)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(Color.commonBlue)
                        .minimumScaleFactor(0.5)
                        .lineLimit(3)
                    Button {
                        gameListVM.getGameThirdPartyDownloadUrl(gamePlatformId: gamePlatformId) { data in
                            if let appURL = URL(string: data) {
                                if UIApplication.shared.canOpenURL(appURL) {
                                    if #available(iOS 10.0, *) {
                                        UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                                    } else {
                                        UIApplication.shared.openURL(appURL)
                                    }
                                } else {
                                    Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                }
                            }
                        }
                    } label: {
                        Text("tp_Click_to_download".localizable)
                            .foregroundColor(.white)
                            .font(.system(size: 20))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .padding(EdgeInsets(top: 10, leading: 15, bottom: 10, trailing: 15))
                            .background(
                                Image("TPButtonBG")
                                    .resizable()
                            )
                    }
                }
                .frame(width: UIScreen.screenWidth / 2)
                .padding(20)
            }
            HStack {
                Spacer()
                Text("tp_already_downloaded".localizable)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color.commonText)
                    .multilineTextAlignment(.center)
                    .padding(20)
                Spacer()
            }
        }
    }
    
    var accountTextField: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("tp_Account".localizable)
                .foregroundColor(.commonText)
                .font(.system(size: 18))
                .padding(.leading, 16)
            HStack {
                Text(accountName)
                    .foregroundColor(.black)
                    .font(.system(size: 20))
                Spacer()
                Button {
                    UIPasteboard.general.setValue(accountName,
                                                  forPasteboardType: UTType.plainText.identifier)
                    Toast.showPositiveMessage(message: "copy_successfully".localizable)
                } label: {
                    Image("TPCopy")
                        .resizable()
                        .frame(width: 20, height: 20)
                }
            }
            .padding(8)
            .frame(height: 48)
            .cornerRadius(5)
            .background(Color.white)
            .padding(EdgeInsets(top: 5, leading: 16, bottom: 20, trailing: 16))
        }
    }
    
    var passwordTextField: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                Text("tp_change_game_login_password".localizable)
                    .foregroundColor(.commonText)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 12))
                HStack {
                    Image("TPSiderRight")
                    Spacer()
                    Image("TPSiderLeft")
                }
                Text("tp_chang_your_password_first_time_login".localizable)
                    .foregroundColor(.commonRed)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 16))
            }
            .padding(.vertical, 5)
            .background(
                Image("TPInstructionBg")
                    .resizable()
                    .frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/)
            )
            .padding(.horizontal, 16)
            
            Text("tp_Password".localizable)
                .foregroundColor(.commonText)
                .font(.system(size: 18))
                .padding(EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 0))
            HStack {
                Button {
                    lblPasswordError = checkValidatePassword()
                    if lblPasswordError.isEmpty {
                        gameListVM.getGameThirdPartyUpdatePassword(gamePlatformId: gamePlatformId, password: password)
                    }
                } label: {
                    Text("tp_change_password".localizable)
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                        .frame(width: 111, height: 44)
                        .background(
                            Image("TPButtonBG")
                                .resizable()
                        )
                }
            }
            .padding(EdgeInsets(top: 5, leading: 16, bottom: 0, trailing: 16))
            if !lblPasswordError.isEmpty {
                Text(lblPasswordError)
                    .font(.system(size: 12))
                    .foregroundColor(.commonRed)
                    .padding(EdgeInsets(top: 5, leading: 16, bottom: 0, trailing: 16))
            }
            Text("tp_new_password_conditions".localizable)
                .foregroundColor(.commonRed)
                .font(.system(size: 14))
                .padding(16)
        }
    }
    
    var footerButton: some View {
        HStack(spacing: 10) {
            VStack {
                Button {
                    gameListVM.getGameThirdPartyTransferToGame(gamePlatformId: gamePlatformId) {
                        Toast.showPositiveMessage(message: "tp_successfully_score_up".localizable
                            .replacingOccurrences(of: "xxx", with: "\(userDataManager.getUserMoney()?.money ?? "")"))
                    }
                } label: {
                    ZStack {
                        Image("TPButtonWithLayer")
                            .resizable()
                            .frame(maxWidth: .infinity)
                        Text("tp_score_up".localizable)
                            .foregroundColor(.white)
                            .font(.system(size: 20))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .padding(EdgeInsets(top: 10, leading: 15, bottom: 10, trailing: 15))
                    }
                }
                .frame(maxWidth: .infinity)
                Text("tp_centre_wallet_game_wallet".localizable)
                    .foregroundColor(.commonText2)
                    .font(.system(size: 10))
            }
            VStack {
                Button {

                } label: {
                    ZStack {
                        Image("TPButtonWithLayer")
                            .resizable()
                            .frame(maxWidth: .infinity)
                        Text("tp_down_score".localizable)
                            .foregroundColor(.white)
                            .font(.system(size: 20))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                            .padding(EdgeInsets(top: 10, leading: 15, bottom: 10, trailing: 15))
                    }
                }
                Text("tp_game_wallet_centre_wallet".localizable)
                    .foregroundColor(.commonText2)
                    .font(.system(size: 10))
            }
        }
        .padding(16)
    }
    
    func checkValidatePassword() -> String {
        if password.isEmpty {
            return "tp_please_enter_password".localizable
        } else if password.count < 6 || password.count > 17 {
            return "tp_new_password_conditions1".localizable
        } else if !password.contains(where: {$0.isNumber }) {
            return "tp_new_password_conditions3".localizable
        } else {
            return ""
        }
    }
}
