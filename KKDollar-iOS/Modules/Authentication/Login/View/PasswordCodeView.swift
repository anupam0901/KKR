//
//  PasswordCodeView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 04/10/23.
//

import SwiftUI

struct PasswordCodeView: View {
    @Binding var text: String
    @Binding var loginType: LoginType
    @Binding var verificationSendButtonTitle: String
    @Binding var phoneVerificationType: PhoneVerificationType

    var didTapSendCode: () -> Void = { }
    
    @State var placeholder: String = "密码".localizable
    var leftImageName: String?
    var placeHoldertextColor: Color = .white
    var textColor: Color = Color.commonText
    var textBackgroundColor: Color = .white.opacity(0.6)
    @State private var minCharLimit: Int = 6
    @State private var maxCharacterLimit: Int = 15
    @State private var isVisibleSecure: Bool = false
    @State var keyboardType: UIKeyboardType = .default
    @State var isAccountPassword: Bool = true
    
    var body: some View {
        ZStack(alignment: .leading) {
            HStack {
                Image("login_password")
                    .resizable()
                    .frame(width: 15, height: 18)
                    .padding(.trailing, 10)
                HStack(spacing: 1) {
                    if phoneVerificationType == .both {
                        ZStack {
                            if isAccountPassword {
                                Image("login_verifyCode_s")
                                    .resizable()
                            }
                            Text("密码".localizable) // password
                                .font(.system(size: 10))
                                .padding(1)
                                .foregroundColor(isAccountPassword ? Color.white : Color.black)
                        }
                        .onTapGesture {
                            maxCharacterLimit = 15
                            isAccountPassword = true
                            placeholder = "密码".localizable // password
                            loginType = .phoneAndPassword
                            Utilize.hideKeyboard()
                        }
                        .frame(width: 50, height: 30)
                        .background(isAccountPassword ? Color.primary : .clear)
                        .cornerRadius(6)
                        
                        ZStack {
                            if isAccountPassword == false {
                                Image("login_verifyCode_s")
                                    .resizable()
                                    .scaledToFill()
                            }
                            Text("验证码".localizable) // Verification code
                                .font(.system(size: 10))
                                .padding(1)
                                .foregroundColor(isAccountPassword ? Color.black : Color.white)
                                .foregroundColor(.red)
                            
                        }
                        .onTapGesture {
                            maxCharacterLimit = 6
                            isAccountPassword = false
                            isVisibleSecure = true
                            placeholder = "验证码".localizable // Verification code
                            loginType = .phoneAndVerification
                            Utilize.hideKeyboard()
                        }
                        .frame(width: 50, height: 30)
                        .background(isAccountPassword ? .clear : Color.primary)
                        .cornerRadius(6)
                        .animation(nil, value: 0)
                    }
                }
                .background(Color.white.opacity(0.5))
                .cornerRadius(6)
                .padding(.leading, -8)
                
                if isVisibleSecure {
                    CustomPlaceholderTextFieldView(text: $text,
                                                   placeHolderString: placeholder,
                                                   textColor: textColor,
                                                   inputAllowString: loginType == .phoneAndVerification ? InputAllow.number.rawValue : "",
                                                   maxCharacterLimit: maxCharacterLimit)
                    .keyboardType(loginType == .phoneAndVerification ? UIKeyboardType.numberPad : UIKeyboardType.default)
                    .font(.system(size: 14))
                } else {
                    CustomPlaceholderSecureField(text: $text,
                                                 placeHolderString: placeholder,
                                                 textColor: textColor,
                                                 inputAllowString: loginType == .phoneAndVerification ? InputAllow.number.rawValue : "",
                                                 maxCharacterLimit: maxCharacterLimit)
                    .keyboardType(loginType == .phoneAndVerification ? UIKeyboardType.numberPad : UIKeyboardType.default)
                    .font(.system(size: 14))
                }
                if isAccountPassword {
                    Button(action: {
                        isVisibleSecure.toggle()
                    }, label: {
                        Image(isVisibleSecure ? "login_btn_password_1" : "login_btn_password_0")
                            .resizable()
                            .frame(width: 15, height: 10)
                    })
                } else {
                    Button(action: didTapSendCode, label: {
                        Text(verificationSendButtonTitle)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color.init(hex: "4C88F7"))
                    })
                }
            }
            .frame(height: 30)
        }
        .onAppear {
            if phoneVerificationType == .password {
                placeholder = "密码".localizable
            } else  if phoneVerificationType == .sms {
                placeholder = "验证码".localizable
            }
        }
        .padding(.vertical, 7)
        .padding(.horizontal, 10)
        .background(textBackgroundColor)
        .cornerRadius(4)
    }
}
