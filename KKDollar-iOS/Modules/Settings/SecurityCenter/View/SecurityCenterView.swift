//
//  SecurityCenter.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 13/9/23.
//

import SwiftUI
import Combine

struct SecurityCenterView: View {
    @StateObject var securityVM = SecurityViewModel()
    @Binding var isFromSettings: Bool
   
    var body: some View {
        ZStack(alignment: .top) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea(.keyboard)
            VStack(spacing: 0) {
                FixedSegmentView(index: $securityVM.tabIndex, items: [mobileWithdrawalSetting.localizable, mobileLoginSetting.localizable])
                
                TabView(selection: $securityVM.tabIndex) {
                    VStack {
                        if securityVM.isLoading {
                            VStack(spacing: Dimens.largePadding) {
                                ShimmerView()
                                    .frame(height: 45)
                                ShimmerView()
                                    .frame(height: 45)
                                ShimmerView()
                                    .frame(height: 45)
                                Spacer()
                            }
                            .padding(Dimens.largePadding)
                        } else {
                            ScrollView {
                                VStack(spacing: Dimens.largePadding) {
                                    if !(securityVM.isFirstUpdateWithdrawPass) {
                                        CustomTextField1(text: $securityVM.oldPassWithdraw,
                                                         placeHolder: mobileOriginalWithdrawalPassword.localizable,
                                                         charLimit: 6,
                                                         fieldType: .password,
                                                         leadingIcon: .lock,
                                                         trailingView: EmptyView(),
                                                         isValidate: $securityVM.oldPassWithdrawValidate,
                                                         validateText: securityVM.oldPassWithdrawValidateText.localizable,
                                                         onTextChange: { _ in
                                            securityVM.checkOldPassWithdraw()
                                        })
                                    }
                                    CustomTextField1(text: $securityVM.newPassWithdraw,
                                                     placeHolder: mobileSetNewWithdrawalPassword.localizable,
                                                     charLimit: 6,
                                                     fieldType: .password,
                                                     leadingIcon: .lock,
                                                     trailingView: EmptyView(),
                                                     isValidate: $securityVM.newPassWithdrawValidate,
                                                     validateText: securityVM.newPassWithdrawValidateText.localizable,
                                                     onTextChange: { _ in
                                        securityVM.checkNewPassWithdraw()
                                    })
                                    CustomTextField1(text: $securityVM.confirmPassWithdraw,
                                                     placeHolder: mobileConfirmNewWithdrawalpassword.localizable,
                                                     charLimit: 6,
                                                     fieldType: .password,
                                                     leadingIcon: .lock,
                                                     trailingView: EmptyView(),
                                                     isValidate: $securityVM.confirmPassWithdrawValidate,
                                                     validateText: securityVM.confirmPassWithdrawValidateText.localizable,
                                                     onTextChange: { _ in
                                        securityVM.checkconfirmPassWithdraw()
                                    })
                                    
                                    if !securityVM.isFirstUpdateWithdrawPass {
                                        ReminderView(text: mobilePwdUpdateWithdrawInfo.localizable)
                                    }
                                }
                                .padding(Dimens.largePadding)
                            }
                            CustomButton(title: mobileSubmit.localizable) {
                                securityVM.setWithdrawSetting { isSucess in
                                    if isSucess {
                                        securityVM.clearWithdrawTextField()
                                        securityVM.isFirstUpdateWithdrawPass = false
                                    }
                                }
                            }.padding(.horizontal, Dimens.largePadding)
                        }
                    }.tag(0)
                    VStack {
                        ScrollView {
                            VStack(spacing: Dimens.largePadding) {
                                CustomTextField1(text: $securityVM.oldPassLogin,
                                                 placeHolder: mobileOriginalLoginPassword.localizable,
                                                 charLimit: 15,
                                                 fieldType: .password,
                                                 leadingIcon: .lock,
                                                 trailingView: EmptyView(),
                                                 isValidate: $securityVM.oldPassLoginValidate,
                                                 validateText: securityVM.oldPassLoginValidateText.localizable,
                                                 onTextChange: { _ in
                                    securityVM.checkOldPassLogin()
                                })
                                CustomTextField1(text: $securityVM.newPassLogin,
                                                 placeHolder: mobileSetNewLoginPassword.localizable,
                                                 charLimit: 15,
                                                 fieldType: .password,
                                                 leadingIcon: .lock,
                                                 trailingView: EmptyView(),
                                                 isValidate: $securityVM.newPassLoginValidate,
                                                 validateText: securityVM.newPassLoginValidateText.localizable,
                                                 onTextChange: { _ in
                                    securityVM.checkNewPassLogin()
                                })
                                CustomTextField1(text: $securityVM.confirmPassLogin,
                                                 placeHolder: mobileConfirmNewLoginpassword.localizable,
                                                 charLimit: 15,
                                                 fieldType: .password,
                                                 leadingIcon: .lock,
                                                 trailingView: EmptyView(),
                                                 isValidate: $securityVM.confirmPassLoginValidate,
                                                 validateText: securityVM.confirmPassLoginValidateText.localizable,
                                                 onTextChange: { _ in
                                    securityVM.checkConfirmPassLogin()
                                })
                                ReminderView(text: mobilePwdUpdateInfo.localizable)
                            }
                            .padding(Dimens.largePadding)
                        }
                        CustomButton(title: mobileSubmit.localizable) {
                            securityVM.setLoginPassword { isSucess in
                                if isSucess {
                                    securityVM.clearLoginTextfield()
                                }
                            }
                        }.padding(.horizontal, Dimens.largePadding)
                    }.tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .background(Color.clear)
            }
            .padding(.vertical, Dimens.largePadding)
        }
        .onAppear {
            securityVM.isFirstUpdateWithdrawPassword()
            if isFromSettings {
                securityVM.tabIndex = 1
            }
        }
      
        .ignoresSafeArea(.keyboard)
        .onTapGesture {
            Utilize.hideKeyboard()
        }
        .titleNav(title: mobileSecurityCenter.localizable)
    }
}
