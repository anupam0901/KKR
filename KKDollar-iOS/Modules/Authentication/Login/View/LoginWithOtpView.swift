//
//  LoginWithOtpView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 14/08/24.
//

import SwiftUI
import Combine

struct LoginWithOtpView: View {
    @State var enteredOTP: String = ""
    private let correctOTP = "123456"
    @State private var keyboardHeight: CGFloat = 0
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("isDarkMode") private var isDarkMode = false
    @State var isSelectedRemeberPassword: Bool = false
    @State var openRegisterView: Bool = false
    @State private var userName = ""
    @State private var countryCode = "+855"
    @State var isShow = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image("registerBGImg")
                    .resizable()
                    .scaledToFit()
                    .frame(width: UIScreen.main.bounds.width,
                           height: UIScreen.main.bounds.height - geo.safeAreaInsets.top)
                    .background(
                        LinearGradient(colors: isDarkMode ? [Color(hex: "2F344B"), Color(hex: "0F121D")] : [Color.white, Color.white],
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
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            
                            Image("tgLogoIcon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 138, height: 82)
                            TextSwiftUI(
                                title: "Phone Login",
                                size: 24,
                                color: .commonText,
                                weight: .black
                            )
                            .padding(.top, 80)
                            
                            CustomTextPhoneFieldAnimation(text: $userName,
                                                          countryText: $countryCode,
                                                          placeHolder: "Mobile Number",
                                                          //                                              fieldType: .mobileNo,
                                                          isStarMark: true,
                                                          leadingIcon: nil,
                                                          errorMessageText: "Please enter Mobile Number",
                                                          minCharacterLimit: 6,
                                                          maxCharacterLimit: 15,
                                                          keyboardType: UIKeyboardType.numberPad,
                                                          content: EmptyView(), onTapCountry: {
                                Utilize.hideKeyboard()
                                self.isShow = true
                            })
                            .sheet(isPresented: $isShow) {
//                                CountryPickerSheet(countryCode: $countryCode, showActionSheet: $isShow)
                            }
                            
                            CustomOTPView(enteredOTP: $enteredOTP)
                            
                                HStack {
                                    TextSwiftUI(
                                        title: "Click send to receive the OTP.",
                                        size: 14,
                                        color: Color.gray1,
                                        weight: .regular
                                    )
                                    
                                    Button {
                                        
                                    } label: {
                                        
                                        TextSwiftUI(
                                            title: "Send",
                                            size: 14,
                                            color: .main,
                                            weight: .regular,
                                            isUnderline: true
                                        )
                                    }
                                }
                            
                            CustomButton(
                                title: "Login",
                                isOutline: false,
                                font: .interSemiBold(size: 16),
                                height: 46
                            ) {
//                                didTapRegister()
                            }
                            
                            HStack {
                                TextSwiftUI(
                                    title: "Don’t have an account yet?",
                                    size: 14,
                                    color: Color.gray1,
                                    weight: .regular
                                )
                                
                                Button {
                                    openRegisterView.toggle()
                                } label: {
                                    
                                    TextSwiftUI(
                                        title: "Register here",
                                        size: 14,
                                        color: .main,
                                        weight: .regular,
                                        isUnderline: true
                                    )
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 50)
                        .frame(maxHeight: .infinity)
                    }
                    .padding(.bottom, keyboardHeight)
                    .onReceive(Publishers.keyboardHeight) { self.keyboardHeight = $0 }
                }
            }
        }
        .background(
            NavigationLink("", destination: RegistrationView(), isActive: $openRegisterView).hidden()
        )
        .navigationBarHidden(true)
    }
}

#Preview {
    LoginWithOtpView()
}
