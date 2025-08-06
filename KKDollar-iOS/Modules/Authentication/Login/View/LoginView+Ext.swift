//
//  LoginView+Ext.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 02/09/24.
//

import Foundation
import SwiftUI

extension LoginView {
    var tabView: some View {
        HStack(spacing: 10) {
            CustomButton(title: mobileAccountLogin.localizable, isOutline: false, font: .interBold(size: 14),
                         textColor: viewModel.loginType == .account ? .white : .commonText,
                         height: 46,
                         radius: 23,
                         bgColor: viewModel.loginType == .account ? .main : .authOptionBtnBg
            ) {
                withAnimation { viewModel.loginType = .account }
                if viewModel.showMobileCaptchaField {
                    viewModel.getCaptcha()
                }
            }
            CustomButton(
                title: mobilePhoneLogin.localizable, isOutline: false, font: .interBold(size: 14),
                textColor: viewModel.loginType == .phone ? .white : .commonText,
                height: 46,
                radius: 23,
                bgColor: viewModel.loginType == .phone ? .main : .authOptionBtnBg
            ) {
                withAnimation { viewModel.loginType = .phone }
//                viewModel.getCountryCode()
                if viewModel.showMobileCaptchaField {
                    viewModel.getCaptcha()
                }
            }
        }
    }
    
    var accountRegisterView: some View {
        VStack(spacing: 16) {

            ZStack {
                CustomTextField1(text: $viewModel.userName,
                                 placeHolder: mobileUsername.localizable,
                                 charLimit: 15,
                                 keyboardType: .alphabet,
                                 fieldType: .email,
                                 isAutoCorrect: false, isStarMark: true,
                                 leadingIcon: .username,
                                 trailingView: EmptyView(),
                                 isValidate: $viewModel.isUsernameValidate,
                                 validateText: viewModel.usernameErrorText.localizable,
                                 isAutoCapitalize: .none,
                                 onTextChange: { _ in
                    viewModel.checkUsername()
                })
//                if registerVM.isSuuccessResponseValidation {
//                    HStack {
//                        Spacer()
//                        Image(systemName: "checkmark.circle")
//                           .foregroundColor(Color.green)
//                           .padding(.trailing, 17)
//                    }
//                }
            }
            CustomTextField1(text: $viewModel.accPassword,
                             placeHolder: mobilePassword.localizable,
                             charLimit: 15,
                             keyboardType: .alphabet,
                             fieldType: .password,
                             isAutoCorrect: false, isStarMark: true,
                             leadingIcon: .lock,
                             trailingView: EmptyView(),
                             isValidate: $viewModel.isPasswordValidate,
                             validateText: viewModel.passwordErrorText.localizable,
                             isAutoCapitalize: .none,
                             onTextChange: { _ in
                viewModel.validatePasswords(text: viewModel.accPassword)
            })
//            PasswordTFVeiw(password: $viewModel.accPassword,
//                           placeHolder: mobilePassword.localizable,
//                           isValidate: $viewModel.isPasswordValidate,
//                           errMsg: $viewModel.passwordErrorText,
//                           onTextChange: {text in
//                viewModel.isPasswordValidate = viewModel.validatePasswords(text: text)
//            })
            
            if viewModel.showAccCaptchaField {
                
                ZStack(alignment: .topTrailing ) {
                    CustomTextField1(
                        text: $viewModel.verificationCode,
                        placeHolder: mobileVerification.localizable,
                        charLimit: 6,
                        fieldType: .normal, isStarMark: true,
                        leadingIcon: .captchaTFIcon,
                        trailingView: Rectangle().fill(.clear).frame(width: 95),
                        isValidate: $viewModel.isMobCaptchaValidate,
                        validateText: viewModel.captchaErrorText.localizable,
                        onTextChange: { _ in
                            viewModel.checkCaptcha(text: viewModel.verificationCode)
                            //                registerVM.checkconfirmPass(text: registerVM.accConfirmPassword)
                        })
                    
                    HStack(spacing: 10) {
                       if viewModel.isLoadingCapcha {
                           ProgressView()
                               .progressViewStyle(.circular)
                       } else {
                           Image(
                               base64String: viewModel.captchaImage
                           )?.resizable().scaledToFit().frame(width: 85, height: 25)
                           Button {
                               viewModel.getCaptcha()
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
                }.frame(height: viewModel.captchaErrorText.count == 0 ? 45 : 57, alignment: .center)
            }
        }
    }
    
    var phoneRegisterView: some View {
        VStack(spacing: 16) {

            CustomTextField1(text: $viewModel.mobileNumber,
                             placeHolder: mobileMobileNumber.localizable, charLimit: 15,
                             keyboardType: .numberPad,
                             fieldType: .mobileNo,
                             isAutoCorrect: false, isStarMark: true, isFormDeposit: false,
                             leadingIcon: nil,
                             trailingView: EmptyView(),
                             isValidate: $viewModel.isPhoneValidate,
                             validateText: viewModel.phoneNumberErrorText.localizable, countryText: viewModel.countryCode,
                             isAutoCapitalize: .none, onTextChange: { _ in
                viewModel.checkPhone()
            }, onTapCountry: {
                Utilize.hideKeyboard()
                if !viewModel.isFetchCountryCode {
                    viewModel.getCountryCode {
                        self.isShow = true
                    }
                } else {
                    self.isShow = true
                }
            })
            .sheet(isPresented: $isShow) {
                CountryPickerSheet(countryCode: $viewModel.countryCode, showActionSheet: $isShow, isSend: $viewModel.isSendOtp, countries: $viewModel.arrCountryCode)
                      }
            if viewModel.showPaaswordField || !viewModel.isShowOtpField() {
//                PasswordTFVeiw(password: $viewModel.mobPassword,
//                               placeHolder: mobilePassword.localizable,
//                               isValidate: $viewModel.isPasswordValidate,
//                               errMsg: $viewModel.passwordErrorText,
//                               onTextChange: { text in
//                    viewModel.isPasswordValidate = viewModel.validatePasswords(text: text)
//                })
                
                CustomTextField1(text: $viewModel.mobPassword,
                                 placeHolder: mobilePassword.localizable,
                                 charLimit: 15,
                                 keyboardType: .alphabet,
                                 fieldType: .password,
                                 isAutoCorrect: false, isStarMark: true,
                                 leadingIcon: .lock,
                                 trailingView: EmptyView(),
                                 isValidate: $viewModel.isPasswordValidate,
                                 validateText: viewModel.passwordErrorText.localizable,
                                 isAutoCapitalize: .none,
                                 onTextChange: { _ in
                    viewModel.validatePasswords(text: viewModel.mobPassword)
                })
                
            }
            
            if viewModel.isShowOtpField() || isOtpSent {
          
                VStack(spacing: 5) {
                    ZStack(alignment: .topTrailing) {
                        CustomTextField1(text: $viewModel.otp,
                                         placeHolder: mobileOtp.localizable,
                                         charLimit: 6, keyboardType: UIKeyboardType.numberPad,
                                         fieldType: .otp, isStarMark: true,
                                         leadingIcon: .leadingOTP,
                                         trailingView: Rectangle().fill(.clear).frame(width: 120),
                                         isValidate: .constant(false),
                                         validateText: "",
                                         onTextChange: { _ in
                            viewModel.checkOtp()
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
                                viewModel.checkPhone()
                            }
                            
                            if !viewModel.mobileNumber.isEmpty && viewModel.mobileNumber.count >= 6 {
                                viewModel.checkUserValidation { success, msg in
                                    if success {
                                        viewModel.sendOtp(mobile: viewModel.mobileNumber, type: 2) { success in
                                            if success {
                                                CustomLoader.hide()
                                                isResendOtp = true
                                                startCountdown()
                                                isOtpSent = !isOtpSent
                                                
                                                let date = Date()
                                                let total = date.addingTimeInterval(TimeInterval(Configuration.otpExpireTime))
                                                let formatter = DateFormatter()
                                                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                                                
                                                let timeString = formatter.string(from: total)
                                                let otpObj = OtpObject(
                                                    number: viewModel.mobileNumber,
                                                    countryCode: viewModel.countryCode,
                                                    totalTime: timeString
                                                )
                                                UserPreference.shared.setOtpObj(obj: otpObj, keys: .login)
                                                Configuration.isLoginOtpSent = true
                                                if isResendOtp && isTimerFinish {
                                                    viewModel.getCaptcha()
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
            if viewModel.showMobileCaptchaField {

                ZStack(alignment: .topTrailing ) {
                    CustomTextField1(
                        text: $viewModel.verificationCode,
                        placeHolder: mobileVerification.localizable,
                        charLimit: 6,
                        fieldType: .normal, isStarMark: true,
                        leadingIcon: .captchaTFIcon,
                        trailingView: Rectangle().fill(.clear).frame(width: 95),
                        isValidate: $viewModel.isMobCaptchaValid,
                        validateText: viewModel.captchaErrorText.localizable,
                        onTextChange: { _ in
                            viewModel.checkCaptcha(text: viewModel.verificationCode)
                            //                registerVM.checkconfirmPass(text: registerVM.accConfirmPassword)
                        })
                    
                    HStack(spacing: 10) {
                       if viewModel.isLoadingCapcha {
                           ProgressView()
                               .progressViewStyle(.circular)
                       } else {
                           Image(
                               base64String: viewModel.captchaImage
                           )?.resizable().scaledToFit().frame(width: 85, height: 25)
                           Button {
                               viewModel.getCaptcha()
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
                }.frame(height: viewModel.captchaErrorText.count == 0 ? 45 : 57, alignment: .center)
            }
        }
    }
}
