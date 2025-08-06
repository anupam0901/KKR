//
//  SettingView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 12/9/23.
//

import SwiftUI

struct SettingView: View {
    @StateObject private var settingVM = SettingViewModel()
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var mainViewModel: MainViewModel
    @EnvironmentObject var memberVM: MemberViewModel
    @EnvironmentObject var userDataManager: UserDataManager
    
    @State private var showLogout = false
    @State private var showActionSheet = false
    @State private var titleSheet: UserModifierType = .username
    @State private var isPushToBankCard = false
    @State private var isShowTheme = false
    @State private var isShowMobileUpdateSheet = false
    @SceneStorage("isRedDotVIP") var isRedDotVIP: Bool = false
    @AppStorage("isBlur") var isBlur: Bool = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea()
            VStack {
                ScrollView {
                    VStack(spacing: 10) {
                            ZStack(alignment: .bottomTrailing) {
                                Image(.profileDummyImg)
                                    .resizable()
                                    .frame(width: 100, height: 100)
                                    .clipShape(.circle)
                            }
                        CustomText(userDataManager.getUserData()?.name ?? "", font: .robotoBold(size: 24))
                            ZStack(alignment: .trailing) {
                                Image(.vipFrame)
                                Text("VIP \(userDataManager.getUserData()?.level ?? 0)")
                                    .font(.system(size: 10))
                                    .italic()
                                    .fontWeight(.bold)
                                    .foregroundColor(.black)
                                    .padding(.trailing, 3)
                            }
                            .padding(.bottom, 20)
                        VStack(alignment: .leading) {
                            Text(mobileAccountVerificationSettings.localizable)
                                .font(.robotoBold(size: 16))
                                .foregroundColor(Color.memberSectionTitle)
                            VStack(spacing: 0) {
                                // MARK: Password Security
                                SettingCell(icon: .passwordSecurityIc,
                                            title: mobilePasswordSecure.localizable,
                                            subtitle: mobilePasswordSetting.localizable,
                                            destination: SecurityCenterView(isFromSettings: .constant(true)))
                                
                                // MARK: Username
                                SettingCell(
                                    icon: .realnameIc,
                                    title: mobileUsername.localizable,
                                    subtitle: UserDataManager.shared.getUserData()?.name ?? mobileUnverified.localizable,
                                    destination: EmptyView()) {
                                        titleSheet = .username
                                        settingVM.username = UserDataManager.shared.getUserData()?.name ?? ""
                                        settingVM.checkUsername()
                                        showActionSheet = true
                                    }
                                
                                // MARK: Mobile number( Removed as per prod requirement)
//                                SettingCell(icon: .mobileIc,
//                                            title: mobileMobileNumber.localizable,
//                                            subtitle: UserDataManager.shared.getUserData()?.phone ?? mobileUnverified.localizable,
//                                            destination: EmptyView()) {
//                                    titleSheet = .mobile
//                                    settingVM.mobileNumber = UserDataManager.shared.getUserData()?.phone ?? ""
//                                    if let areaCode = UserDataManager.shared.getUserData()?.phoneAreaCode, areaCode != "null" && areaCode.count > 0 {
//                                        if areaCode.hasPrefix("+") {
//                                            settingVM.countryCode = areaCode
//                                        } else {
//                                            settingVM.countryCode = "+\(areaCode)"      
//                                        }
//                                    } else {
//                                        settingVM.countryCode = "+855"
//                                    }
//
//                                    settingVM.checkPhone()
//                                    isShowMobileUpdateSheet = true
//                                }
                                
                                // MARK: Email Address
                                SettingCell(icon: .emailAddressIc,
                                            title: mobileEmailAddress.localizable,
                                            subtitle: UserDataManager.shared.getUserData()?.email ?? mobileUnverified.localizable,
                                            destination: EmptyView()) {
                                    titleSheet = .email
                                    settingVM.email = UserDataManager.shared.getUserData()?.email ?? ""
                                    settingVM.checkEmail()
                                    showActionSheet = true
                                }
                                
                                // MARK: Theme
                                SettingCell(icon: .themeIc,
                                            title: mobileTheme.localizable,
                                            destination: EmptyView()) {
                                    isShowTheme = true
                                }
                                
                                // MARK: Logout
                                SettingCell(icon: .logoutIc,
                                            title: mobileLogout.localizable,
                                            titleColor: .red,
                                            isLast: true,
                                            destination: EmptyView()) {
                                    self.showLogout = true
                                }.actionSheet(isPresented: $showLogout) {
                                    ActionSheet(title: Text(mobileLogoutConfirmation.localizable), message: nil, buttons: [
                                        .default(Text(mobileConfirm.localizable), action: {
                                            UserDataManager.shared.logoutUser()
                                            mainViewModel.selectedTab = 0
                                            isRedDotVIP = false
                                            mainViewModel.isRedDotRolling = false
                                        }),
                                        .cancel(Text(mobileCancel.localizable)) {}
                                    ])
                                }
                            }
                            .padding(.horizontal, 16)
                            .background(Color.cardBg)
                            .cornerRadius(16)
                        }
                            
                    }
                    .padding(EdgeInsets(top: 10, leading: 16, bottom: 20, trailing: 16))
                }                
            }
            .ignoresSafeArea(.keyboard)
        }
        .titleNav(title: mobileSetting.localizable)
        .onAppear {
//            settingVM.getCountryCode {}
            settingVM.username = UserDataManager.shared.getUserData()?.name ?? ""
            settingVM.email = UserDataManager.shared.getUserData()?.email ?? ""
        }
        .customSheet(isPresented: $showActionSheet, height: 210, onDismiss: {
            isBlur = false
            showActionSheet = false
        }, content: {
            SettingBottomSheetTextBox(showActionSheet: $showActionSheet, titleSheet: $titleSheet).environmentObject(settingVM)
        })
        .onChange(of: settingVM.countryCode) {_ in
          
        }
//        .fullScreenCover(isPresented: $isShowMobileUpdateSheet) {
//            PhoneNumberUpdateView(isShow: $isShowMobileUpdateSheet).environmentObject(settingVM)
//        }
        .fullScreenCover(isPresented: $isShowTheme) {
            DarkModeView(isShowTheme: $isShowTheme)
        }
    }
}
