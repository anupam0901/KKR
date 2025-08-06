//
//  SettingBottomSheetTextBox.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 7/11/24.
//

import SwiftUI

struct SettingBottomSheetTextBox: View {
    @Binding var showActionSheet: Bool
    @EnvironmentObject var settingVM: SettingViewModel
    @Binding var titleSheet: UserModifierType
    @AppStorage("isBlur") var isBlur: Bool = false
    
    var body: some View {
        VStack(spacing: Dimens.largePadding) {
            HStack {
                Button {
                    isBlur = false
                    showActionSheet = false
                } label: {
                    Image(systemName: "xmark")
                        .foregroundColor(Color.commonText)
                }
                Spacer()
            }
            .frame(height: 40)
            .overlay(CustomText(titleSheet.rawValue.localizable, font: .interBold(size: 18)))
            
            if titleSheet == .username {
                ZStack(alignment: .center) {
                    CustomTextField1(text: $settingVM.username,
                                     placeHolder: mobileUsername.localizable,
                                     charLimit: 15,
                                     fieldType: .normal,
                                     isAutoCorrect: false,
                                     leadingIcon: .username,
                                     trailingView: EmptyView(),
                                     isValidate: $settingVM.usernameValidate,
                                     validateText: settingVM.usernameValidateText.localizable,
                                     isAutoCapitalize: .none,
                                     onTextChange: { _ in
                        settingVM.checkUsername()
                    })
                    
                    if !settingVM.usernameValidate {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle")
                               .foregroundColor(Color.green)
                               .padding(.trailing, 17)
                        }
                    }
                }
             
            } else if titleSheet == .email {
                CustomTextField1(text: $settingVM.email,
                                 placeHolder: mobileEmailAddress.localizable,
                                 charLimit: 100,
                                 keyboardType: .emailAddress,
                                 fieldType: .normal,
                                 isAutoCorrect: false,
                                 leadingIcon: .emailTFIc,
                                 trailingView: EmptyView(),
                                 isValidate: $settingVM.emailValidate,
                                 validateText: settingVM.emailValidateText.localizable,
                                 isAutoCapitalize: .none,
                                 onTextChange: { _ in
                    settingVM.checkEmail()
                })
            }

            CustomButton(title: mobileSave.localizable, isDisabled: settingVM.disableSaveBtn) {
                settingVM.updateUserDataAPI(type: titleSheet) {
                    isBlur = false
                    showActionSheet = false
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Dimens.largePadding)
        .onAppear {
            isBlur = true
        }
        .onDisappear {
            isBlur = false
        }
    }
}
