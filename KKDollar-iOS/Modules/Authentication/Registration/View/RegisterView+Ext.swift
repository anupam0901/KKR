//
//  RegisterView+Ext.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 02/09/24.
//

import Foundation
import SwiftUI

extension RegistrationView {
    var tabView: some View {
        HStack(spacing: 10) {
            CustomButton(
                title: mobileAccountRegistration.localizable,
                isOutline: false,
                font: .interBold(size: 14),
                textColor: registerVM.registerType == .account ? .white : .commonText,
                height: 46,
                radius: 23,
                bgColor: registerVM.registerType == .account ? .main : .authOptionBtnBg
            ) {
                withAnimation {
                    registerVM.registerType = .account
                }
                if registerVM.showAccCaptchaField {
                    registerVM.getCaptcha(completion: { success in
                        if success {
                            
                        }
                    })
                }
            }
            CustomButton(
                title: mobilePhoneRegistration.localizable,
                isOutline: false,
                font: .interBold(size: 14),
                textColor: registerVM.registerType == .phone ? .white : .commonText,
                height: 46,
                radius: 23,
                bgColor: registerVM.registerType == .phone ? .main : .authOptionBtnBg
            ) {
                withAnimation {
                    registerVM.registerType = .phone
//                    registerVM.getCountryCode {}
                }
                if registerVM.showMobileCaptchaField {
                    registerVM.getCaptcha(completion: { success in
                        if success {
                           
                        }
                    })
                }
            }
        }
    }
    
    var accountRegisterView: some View {
        VStack(spacing: 16) {
            // MARK: Username Pasword TF
            ZStack {
                CustomTextField1(text: $registerVM.userName,
                                 placeHolder: mobileUsername.localizable,
                                 charLimit: 15,
                                 fieldType: .normal,
                                 isAutoCorrect: false, isStarMark: true,
                                 leadingIcon: .username,
                                 trailingView: EmptyView(),
                                 isValidate: $registerVM.isUsernameValid,
                                 validateText: registerVM.usernameErrorText.localizable,
                                 isAutoCapitalize: .none,
                                 onTextChange: { _ in
                    registerVM.checkUsername()
                })
                if registerVM.isSuuccessResponseValidation {
                    HStack {
                        Spacer()
                        Image(systemName: "checkmark.circle")
                           .foregroundColor(Color.green)
                           .padding(.trailing, 17)
                    }
                }
            }
            // MARK: Pasword TF
            CustomTextField1(text: $registerVM.accPassword,
                             placeHolder: mobilePassword.localizable,
                             charLimit: 24,
                             fieldType: .password, isStarMark: true,
                             leadingIcon: .lock,
                             trailingView: EmptyView(),
                             isValidate: $registerVM.isPasswordValid,
                             validateText: registerVM.passwordErrorText.localizable,
                             onTextChange: { _ in
                registerVM.checkPass(text: registerVM.accPassword)
            })
            .frame(height: registerVM.passwordErrorText.count > 0 ? 50 : 45)
            // MARK: Confirm Pasword TF
            CustomTextField1(text: $registerVM.accConfirmPassword,
                             placeHolder: mobileConfirmNewPassword.localizable,
                             charLimit: 24,
                             fieldType: .password, isStarMark: true,
                             leadingIcon: .lock,
                             trailingView: EmptyView(),
                             isValidate: $registerVM.isConfirmPasswordValid,
                             validateText: registerVM.confirmPasswordErrorText.localizable,
                             onTextChange: { _ in
                registerVM.checkconfirmPass(text: registerVM.accConfirmPassword)
            })
            // MARK: Captcha TF
            if registerVM.showAccCaptchaField {
               
                ZStack(alignment: .topTrailing ) {
                    CustomTextField1(
                        text: $registerVM.accCaptcha,
                        placeHolder: mobileVerification.localizable,
                        charLimit: 6,
                        fieldType: .normal, isStarMark: true,
                        leadingIcon: .captchaTFIcon,
                        trailingView: Rectangle().fill(.clear).frame(width: 95),
                        isValidate: $registerVM.isAccCaptchaValid,
                        validateText: registerVM.captchaErrorText.localizable,
                        onTextChange: { _ in
                            registerVM.checkCaptcha(text: registerVM.accCaptcha)
                            //                registerVM.checkconfirmPass(text: registerVM.accConfirmPassword)
                        })
                    
                    HStack(spacing: 10) {
                       if registerVM.isLoadingCapcha {
                           ProgressView()
                               .progressViewStyle(.circular)
                       } else {
                           Image(
                               base64String: registerVM.captchaImage
                           )?.resizable().scaledToFit().frame(width: 85, height: 25)
                           Button {
                               registerVM.getCaptcha(completion: { success in
                                   if success {
                                       
                                   }
                               })
                           } label: {
                               Image(.refreshCaptcha)
                                   .resizable()
                                   .scaledToFit()
                                   .frame(width: 24, height: 24)
                           }
                       }
                    }.padding(.trailing, 8)
//                        .padding(.top, 5)
                        .frame(height: 45, alignment: .center)
                }.frame(height: registerVM.captchaErrorText.count == 0 ? 45 : 57, alignment: .center)
            }
        }
    }
    
    var phoneRegisterView: some View {
        VStack(spacing: 16) {
            // MARK: Phone number TF

            CustomTextField1(text: $registerVM.mobileNumber,
                             placeHolder: mobileMobileNumber.localizable, charLimit: 15,
                             keyboardType: .numberPad,
                             fieldType: .mobileNo,
                             isAutoCorrect: false,
                             leadingIcon: nil,
                             trailingView: EmptyView(),
                             isValidate: $registerVM.isPhoneValidate,
                             validateText: registerVM.phoneNumberErrorText.localizable, countryText: registerVM.countryCode,
                             isAutoCapitalize: .none, onTextChange: { _ in
                registerVM.checkPhone()
            }, onTapCountry: {
                Utilize.hideKeyboard()
                if !registerVM.isFetchCountryCode {
                    registerVM.getCountryCode {
                        self.isShow = true
                    }
                } else {
                    self.isShow = true
                }
            })
            .sheet(isPresented: $isShow) {
                CountryPickerSheet(countryCode: $registerVM.countryCode, showActionSheet: $isShow, isSend: $registerVM.isSendOtp, countries: $registerVM.arrCountryCode)
                       }
            
            if registerVM.showPaaswordField || !registerVM.isShowOtpField() {
                // MARK: Pasword TF
                CustomTextField1(text: $registerVM.mobPassword,
                                 placeHolder: mobilePassword.localizable,
                                 charLimit: 24,
                                 fieldType: .password, isStarMark: true,
                                 leadingIcon: .lock,
                                 trailingView: EmptyView(),
                                 isValidate: $registerVM.isPasswordValid,
                                 validateText: registerVM.passwordErrorText.localizable,
                                 onTextChange: { _ in
                    registerVM.checkPass(text: registerVM.mobPassword)
                })
                // MARK: Confirm Pasword TF
                CustomTextField1(text: $registerVM.mobConfirmPassword,
                                 placeHolder: mobileConfirmNewPassword.localizable,
                                 charLimit: 24,
                                 fieldType: .password, isStarMark: true,
                                 leadingIcon: .lock,
                                 trailingView: EmptyView(),
                                 isValidate: $registerVM.isConfirmPasswordValid,
                                 validateText: registerVM.confirmPasswordErrorText.localizable,
                                 onTextChange: { _ in
                    registerVM.checkconfirmPass(text: registerVM.mobConfirmPassword)
                })
            }
            // MARK: OTP TF
            if registerVM.isShowOtpField() || isOtpSent {
                VStack(spacing: 5) {
                    ZStack(alignment: .topTrailing) {
                        CustomTextField1(text: $registerVM.otp,
                                         placeHolder: mobileOtp.localizable,
                                         charLimit: 6, keyboardType: UIKeyboardType.numberPad,
                                         fieldType: .otp, isStarMark: true,
                                         leadingIcon: .leadingOTP,
                                         trailingView: Rectangle().fill(.clear).frame(width: 120),
                                         isValidate: .constant(false),
                                         validateText: "",
                                         onTextChange: { _ in
                            registerVM.checkOtp()
                            //                registerVM.checkconfirmPass(text: registerVM.accConfirmPassword)
                        })
                        CustomButton(
                            title: !isResendOtp ? mobileSendOtp.localizable : mobileResendOtp.localizable,
                            isOutline: false,
                            font: .interRegular(size: 16),
                            width: !isOtpSent ? 100 : 118,
                            height: 36,
                            radius: 8,
                            bgColor: !isOtpSent ? .main : Color(hex: "7A271A")
                        ) {
                            DispatchQueue.main.async {
                                Utilize.hideKeyboard()
                            }
                            DispatchQueue.main.async {
                                registerVM.checkPhone()
                            }
                            if !registerVM.mobileNumber.isEmpty && registerVM.mobileNumber.count >= 6 {
                                registerVM.checkUserValidation { success, msg in
                                    if success {
                                        registerVM.sendOtp { success in
                                            if success {
                                                CustomLoader.hide()
                                                isResendOtp = true
                                                startCountdown()
                                                isOtpSent = !isOtpSent
                                                let date = Date()
                                                let total = date.addingTimeInterval(TimeInterval(Configuration.otpExpireTime))
                                                let formatter = DateFormatter()
                                                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                                                let formattedExpiration = formatter.string(from: total)
                                                let otpObj = OtpObject(
                                                    number: registerVM.mobileNumber,
                                                    countryCode: registerVM.countryCode,
                                                    totalTime: formattedExpiration
                                                )
                                                UserPreference.shared.setOtpObj(obj: otpObj, keys: .register)
                                                Configuration.isRegisterOtpSent = true
                                                if isResendOtp && isTimerFinish {
                                                    registerVM.getCaptcha(completion: { success in
                                                        if success {
                                                            
                                                        }
                                                    })
                                                }
                                            } else {
                                                CustomLoader.hide()
                                            }
                                        }
                                    } else {
                                        CustomLoader.hide()
                                        AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: msg)
                                    }
                                }
                            } 
                        }
                        .padding(.trailing, 6)
                        .padding(.top, 5)
                        .disabled(!isOtpSent ? false : true)
                        .id(isOtpSent)
                    }
                    
                    if isOtpSent {
                        HStack {
                            Text(mobileForYourSecurityTheCodeWillExpireIn.localizable)
                                .font(.interRegular(size: 12))
                                .foregroundColor(.commonText)
                            + Text(" \(verificationButtonTitle).")
                                .font(.interSemiBold(size: 12))
                                .foregroundColor(.main)
                            Spacer()
                        }
                    }
                }
            }
            
            // MARK: Captcha TF
            if registerVM.showMobileCaptchaField {
                ZStack(alignment: .topTrailing ) {
                    CustomTextField1(
                        text: $registerVM.mobCaptcha,
                        placeHolder: mobileVerification.localizable,
                        charLimit: 6,
                        fieldType: .normal, isStarMark: true,
                        leadingIcon: .captchaTFIcon,
                        trailingView: Rectangle().fill(.clear).frame(width: 95),
                        isValidate: $registerVM.isMobCaptchaValid,
                        validateText: registerVM.captchaErrorText.localizable,
                        onTextChange: { _ in
                            registerVM.checkCaptcha(text: registerVM.mobCaptcha)
                            //                registerVM.checkconfirmPass(text: registerVM.accConfirmPassword)
                        })
                    
                    HStack(spacing: 10) {
                       if registerVM.isLoadingCapcha {
                           ProgressView()
                               .progressViewStyle(.circular)
                       } else {
                           Image(
                               base64String: registerVM.captchaImage
                           )?.resizable().scaledToFit().frame(width: 85, height: 25)
                           Button {
                               registerVM.getCaptcha(completion: { success in
                                   if success {
                                       
                                   }
                               })
                           } label: {
                               Image(.refreshCaptcha)
                                   .resizable()
                                   .scaledToFit()
                                   .frame(width: 24, height: 24)
                           }
                       }
                    }.padding(.trailing, 8)
//                        .padding(.top, 5)
                        .frame(height: 45, alignment: .center)
                }.frame(height: registerVM.captchaErrorText.count == 0 ? 45 : 57, alignment: .center)
            }
        }
    }
   
}
