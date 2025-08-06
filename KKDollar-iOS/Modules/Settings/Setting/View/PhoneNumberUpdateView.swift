//
//  PhoneNumberUpdateView.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 7/11/24.
//

import SwiftUI

struct PhoneNumberUpdateView: View {
    @AppStorage("isBlur") var isBlur: Bool = false
    @Binding var isShow: Bool
    @EnvironmentObject var settingVM: SettingViewModel
    
    @State private var isShowCountries: Bool = false
    var body: some View {
        if isShow {
            ZStack {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        isBlur = false
                        isShow = false
                    }
                VStack(alignment: .leading) {
                    CustomText(mobileMobileNumber.localizable, font: .interBold(size: 18))
                    ZStack {
                        CustomTextField1(text: $settingVM.mobileNumber,
                                         placeHolder: mobileMobileNumber.localizable, charLimit: 15,
                                         keyboardType: .numberPad,
                                         fieldType: .mobileNo,
                                         isAutoCorrect: false,
                                         leadingIcon: nil,
                                         trailingView: EmptyView(),
                                         isValidate: $settingVM.mobileNumberValidate,
                                         validateText: settingVM.mobileNumberValidateText.localizable, countryText: settingVM.countryCode,
                                         isAutoCapitalize: .none, onTextChange: { _ in
                            settingVM.checkPhone()
                        }, onTapCountry: {
                            Utilize.hideKeyboard()
                            if !settingVM.isFetchCountryCode {
                                settingVM.getCountryCode {
                                    self.isShowCountries = true
                                }
                            } else {
                                self.isShowCountries = true
                            }
                        })
                        if !settingVM.mobileNumberValidate {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle")
                                   .foregroundColor(Color.green)
                                   .padding(.trailing, 17)
                            }
                        }
                        
                    }
                        .padding(.bottom, 5)
                   
                    HStack {
                        CustomButton(title: mobileCancel.localizable, isOutline: true, font: .interBold(size: 16), bgColor: .btnBG) {
                            withAnimation {
                                isBlur = false
                                isShow = false
                            }
                        }
                        CustomButton(title: mobileSave.localizable, font: .interBold(size: 16), isDisabled: settingVM.disableSaveBtn) {
                            settingVM.findAllMobileNumbers { isSucces in
                                if isSucces {
                                    settingVM.updateUserDataAPI(type: .mobile) {
                                        isBlur = false
                                        isShow = false
                                    }
                                }
                            }
                        }
                    }
                    
                }
                .padding(16)
                .background(Color.cardBg)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.3), radius: 5)
                .padding(.horizontal, 16)
            }
            .sheet(isPresented: $isShowCountries) {
                CountryPickerSheet(countryCode: $settingVM.countryCode, showActionSheet: $isShowCountries, isSend: .constant(false), countries: $settingVM.arrCountryCode) {
                    settingVM.checkPhone()
                }
            }
            .background(TransparentView())
            .onAppear {
                print("$settingVM.countryCode", settingVM.countryCode)
                isBlur = true
            }
            .onDisappear {
                isBlur = false
            }
        }
    }
}
