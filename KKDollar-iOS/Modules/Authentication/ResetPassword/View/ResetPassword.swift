//
//  ResetPassword.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 24/08/24.
//

import SwiftUI
import Combine

struct ResetPassword: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @Environment(\.presentationMode) var presentationMode
    @Binding var countryCode: String
    @Binding var mobile: String
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var err = ""
    @State var passErrText = ""
    @State var newPassErrText = ""
    @State private var keyboardHeight: CGFloat = 0
    @State var isShow = false
    @State var passValidate = false
    @State var newPassValidate = false
    @State var presentLoginScreen = false
    @StateObject var loginVM = LoginViewModel()
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image("registerBGImg")
                    .resizable()
                    .scaledToFit()
                    .frame(width: UIScreen.main.bounds.width,
                           height: UIScreen.main.bounds.height - geo.safeAreaInsets.top)
                    .background(
                        LinearGradient(colors: isDarkMode ? [Color(hex: "2F344B"), Color(hex: "131625"), Color(hex: "0F121D")] : [Color.white, Color.white],
                                       startPoint: .top,
                                       endPoint: .bottom))
                    .edgesIgnoringSafeArea([.leading, .trailing, .bottom])
                //                    .ignoresSafeArea()
                    .onTapGesture {
                        Utilize.hideKeyboard()
                    }
                VStack {
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image("arrow_left")
                                .imageScale(.large)
                                .frame(width: 60, height: 40)
                        }
                        Spacer()
                    }
                    .frame(width: UIScreen.main.bounds.width, height: 40)
                    //                    .background(.red)
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            
                            Image("tgLogoIcon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 138, height: 82)
                            TextSwiftUI(
                                title: (mobileResetPassword.localizable),
                                size: 24,
                                color: .commonText,
                                weight: .black
                            )
                            .padding(.top, 50)
                            
                            CustomTextPhoneFieldAnimation(text: $mobile,
                                                          countryText: $countryCode,
                                                          placeHolder: mobileMobileNumber.localizable,
                                                          isStarMark: true,
                                                          leadingIcon: nil,
                                                          errorMessageText: "Please enter Mobile Number",
                                                          isDisable: true,
                                                          minCharacterLimit: 6,
                                                          maxCharacterLimit: 15,
                                                          keyboardType: UIKeyboardType.numberPad,
                                                          content: EmptyView(),
                                                          onTapCountry: {
                            })
                            CustomTextField1(text: $password,
                                             placeHolder: mobilePassword.localizable,
                                             charLimit: 15,
                                             fieldType: .password, isStarMark: true,
                                             leadingIcon: .lock,
                                             trailingView: EmptyView(),
                                             isValidate: $passValidate,
                                             validateText: passErrText.localizable,
                                             onTextChange: { _ in
                                self.checkPass()
                            })
                            
                            CustomTextField1(text: $confirmPassword,
                                             placeHolder: mobileConfirmNewPassword.localizable,
                                             charLimit: 15,
                                             fieldType: .password, isStarMark: true,
                                             leadingIcon: .lock,
                                             trailingView: EmptyView(),
                                             isValidate: $newPassValidate,
                                             validateText: newPassErrText.localizable,
                                             onTextChange: { _ in
                                self.checkNewPass()
                            })
                            CustomButton(
                                title: mobileConfirm.localizable,
                                isOutline: false,
                                font: .interSemiBold(size: 16),
                                height: 46
                            ) {
                                self.checkPass()
                                self.checkNewPass()
                                if !passValidate && !newPassValidate {
                                    var dict: [String: Any] = [:]
                                    dict = [
                                        "password": password,
                                        "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
                                        "phone": mobile.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                                        "confirmPassword": confirmPassword
                                    ]
                                    loginVM.resetPassword(param: dict) { success in
                                        if success {
                                            presentLoginScreen = true
                                        }
                                    }
                                } 
                            }
                            Spacer()
                            
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 42)
                        .frame(maxHeight: .infinity)
                    }
                }
                .padding(.bottom, keyboardHeight)
                .onReceive(Publishers.keyboardHeight) { self.keyboardHeight = $0 }
            }
        }
        .background(NavigationLink("", destination: LoginView(isFromRegister: true), isActive: $presentLoginScreen).hidden())
        .navigationBarHidden(true)
    }
    
    func checkPass() {
        if password.isEmpty {
            passValidate = true
            passErrText = mobilePasswordRequired
        } else if password.count < 6 || !password.isContainsLettersAndNumbers() {
            passValidate = true
            passErrText = mobilepassword6To15LettersNumbers
        } else {
            passValidate = false
            passErrText = ""
        }
    }
    
    func checkNewPass() {
        if confirmPassword.isEmpty {
            newPassValidate = true
            newPassErrText = mobilePasswordRequired
        } else if confirmPassword.count < 6 || !confirmPassword.isContainsLettersAndNumbers() {
            newPassValidate = true
            newPassErrText = mobilepassword6To15LettersNumbers
        } else if password != confirmPassword {
            newPassValidate = true
            newPassErrText = mobilePasswordDoesNotMatch
        } else {
            newPassValidate = false
            newPassErrText = ""
        }
    }
}
