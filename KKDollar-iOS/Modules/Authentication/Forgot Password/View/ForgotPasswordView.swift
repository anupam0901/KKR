//
//  ForgotPasswordView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 24/08/24.
//

import SwiftUI
import Combine
import Kingfisher

struct ForgotPasswordView: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isAuthScreen") var isAuthScreen: Bool = false
    @Environment(\.presentationMode) var presentationMode
    @State var isShow = false
    @State var isRegisterOpen: Bool = false
    @State var isResetPassOpen: Bool = false
    @State var isSupportOpen: Bool = false
    @State private var keyboardHeight: CGFloat = 0
    @State private var isOtpSent: Bool = false
    @State private var isResendOtp: Bool = false
    @State private var isTimerFinish: Bool = false
    @State private var isCustomerSupport: Bool = false
    @State var enteredBG: Bool = false
    @Environment(\.scenePhase) var scenePhase
    @State var remainingTime: Int = Configuration.otpExpireTime
    @State private var timer: Timer?
    @StateObject var viewModel = HomeViewModel()
    @StateObject var loginVM = LoginViewModel()
    var verificationButtonTitle: String {
           let minutes = remainingTime / 60
           let seconds = remainingTime % 60
           return String(format: "%02d:%02d", minutes, seconds)
       }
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
                    .onTapGesture { Utilize.hideKeyboard() }
                VStack {
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }, label: {
                            Image("arrow_left")
                                .imageScale(.large)
                                .frame(width: 60, height: 40)
                        })
                        Spacer()
                    }
                    .frame(width: UIScreen.main.bounds.width, height: 40)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            if let logoUrl = UserPreference.shared.getLogoImageUrl() {
                                KFImage(URL(string: logoUrl))
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 138, height: 82)
                            } else {
                                Image(.placeHolder)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 138, height: 82)
                            }
                            TextSwiftUI(title: (mobileForgetPassword.localizable), size: 24, color: .commonText, weight: .black)
                            .padding(.top, 50)
                            numberField
                            
                            if loginVM.isSendOtpForgotPass {
                                Group {
                                    VStack(spacing: 5) {
                                        CustomTextFieldAnimation(text: $loginVM.otp,
                                                                 placeHolder: mobileOtp.localizable,
                                                                 fieldType: .otp,
                                                                 isStarMark: true,
                                                                 leadingIcon: .leadingOTP, // will replace with new one
                                                                 errorMessageText: loginVM.otpErrorText.localizable,
                                                                 minCharacterLimit: 6,
                                                                 maxCharacterLimit: 6,
                                                                 isValidate: .constant(false),
                                                                 keyboardType: UIKeyboardType.numberPad,
                                                                 isOtpSent: isOtpSent,
                                                                 content: CustomButton(
                                                                    title: !isResendOtp ? mobileSendOtp.localizable :  mobileResendOtp.localizable,
                                                                    isOutline: false,
                                                                    font: .interRegular(size: 16),
                                                                    width: !isOtpSent ? 100 : 118,
                                                                    height: 36,
                                                                    radius: 8,
                                                                    bgColor: !isOtpSent ? .main : Color(hex: "7A271A")
                                                                 ) {
                                                                     sendOtp()
                                                                 }
                                            .disabled(isOtpSent)
                                                                 , onTextChange: { _ in
                                            loginVM.isOtpValidate = loginVM.validateOtp()
                                        })
                                        .padding(.trailing, 5)
                                        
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
                                    CustomButton(
                                        title: mobileSubmit.localizable,
                                        isOutline: false,
                                        font: .interSemiBold(size: 16),
                                        height: 46
                                    ) {
                                        self.submitAction()
                                    }
                                }
                                }
                            HStack(spacing: 16) {
                                Rectangle()
                                    .fill(.gray)
                                    .frame(height: 1)
                                
                                TextSwiftUI(title: "Or", size: 16, color: .gray, weight: .semibold)
                                Rectangle()
                                    .fill(.gray)
                                    .frame(height: 1)
                                
                            }
                            CustomButton(
                                title: mobileContactSupport.localizable, isOutline: true, font: .interSemiBold(size: 16), height: 46,
                                bgColor: .btnBG
                            ) {
                                Utilize.popToRootView(animated: false)
                                isCustomerSupport = true
                                Configuration.isContactSupport.toggle()
                            }
                            
                            HStack {
                                TextSwiftUI(title: mobileDontHaveAccountYet.localizable, size: 14, color: Color.gray1, weight: .regular)
                                    Button {
                                    isRegisterOpen.toggle()
                                } label: {
                                    TextSwiftUI(title: mobileRegisterHere.localizable, size: 14, color: .main, weight: .regular, isUnderline: true)
                                }
                            }
                            Spacer()
                            
                            HStack {
                                Spacer()
                                CustomText("\(mobileVersion.localizable) \(appVersion ?? "") \(Constants.name)", textColor: .commonGray, font: .roboto(size: 12))
                                Spacer()
                            }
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
        .background(
            NavigationLink("", destination: RegistrationView(), isActive: $isRegisterOpen).hidden()
        )
        .background(
            NavigationLink("", destination: ResetPassword(countryCode: $loginVM.countryCode, mobile: $loginVM.mobileNumber), isActive: $isResetPassOpen).hidden()
        )
        .onAppear {
            timerSetup()
            viewModel.isCountryCodeFetch = false
        }
        .onDisappear {
            if isCustomerSupport {
                isAuthScreen = false
            }
            stopCountdown()
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                print("Active")
                enteredBG = false
                timerSetup()
            } else if newPhase == .inactive {
                print("Inactive")
            } else if newPhase == .background {
                print("Background")
                enteredBG = true
                stopCountdown()
            }
        }
        // MARK: Removed as per requirement
//        .onChange(of: $loginVM.mobileNumber.wrappedValue) {_ in
//            if isTimerFinish {
//                isOtpSent = false
//                isResendOtp = false
//            }
//        }
        .navigationBarHidden(true)
    }
    
    func sendOtp() {
        if !$loginVM.mobileNumber.wrappedValue.isEmpty && $loginVM.mobileNumber.wrappedValue.count >= 6 {
            self.checkUserValidation { success, msg in
                if success {
                    loginVM.sendOtp(mobile: $loginVM.mobileNumber.wrappedValue, type: 3) { success in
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
                               number: loginVM.mobileNumber,
                               countryCode: loginVM.countryCode,
                               totalTime: timeString
                            )
                            print("xxxxxx", timeString)
                            UserPreference.shared.setOtpObj(obj: otpObj, keys: .forgotPass)
                            Configuration.isForgotPassOtpSent = true
                        } else {
                            CustomLoader.hide()
                        }
                    }
                } else {
                    CustomLoader.hide()
                    AlertMessage.shared.showAlert(message: msg)
                }
            }
        } else {
            AlertMessage.shared.showAlert(title: mobileAlert, message: mobilePleaseEnterValidInput)
        }
    }
    var numberField: some View {
        CustomTextPhoneFieldAnimation(text: $loginVM.mobileNumber,
                                      countryText: $loginVM.countryCode,
                                      placeHolder: mobileMobileNumber.localizable,
                                      isStarMark: true,
                                      leadingIcon: nil,
                                      errorMessageText: loginVM.phoneNumberErrorText.localizable,
                                      minCharacterLimit: 6,
                                      maxCharacterLimit: 15,
                                      isValidate: loginVM.isPhoneValidate,
                                      keyboardType: UIKeyboardType.numberPad,
                                      content: EmptyView(), onTextChange: { text in
            loginVM.isPhoneValidate = loginVM.isValidPhoneNUmber(phoneNumber: text)
        },
                                      onTapCountry: {
            Utilize.hideKeyboard()
            if !viewModel.isCountryCodeFetch {
                viewModel.getCountryCode {
                    self.isShow = true
                }
            } else {
                self.isShow = true
            }
            
        }, onValid: {
        })
        .sheet(isPresented: $isShow) {
            CountryPickerSheet(
                countryCode: $loginVM.countryCode,
                showActionSheet: $isShow,
                isSend: $loginVM.isSendOtpForgotPass,
                countries: $viewModel.arrCountryCode
            )
        }
    }
    
    func submitAction() {
        if !$loginVM.mobileNumber.wrappedValue.isEmpty &&
            $loginVM.mobileNumber.wrappedValue.count >= 6 &&
            !$loginVM.otp.wrappedValue.isEmpty &&
            $loginVM.otp.wrappedValue.count == 6 {
            var dict: [String: Any] = [:]
            dict = [
                "deviceId": Utilize.getDevideId(),
                "phoneAreaCode": $loginVM.countryCode.wrappedValue.replacingOccurrences(of: "+", with: ""),
                "phone": $loginVM.mobileNumber.wrappedValue.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "validCode": $loginVM.otp.wrappedValue,
                "type": 3
            ]
            loginVM.forgotPassword(param: dict) { success in
                if success {
                    if loginVM.navigateToResetpass {
                        self.isResetPassOpen = loginVM.navigateToResetpass
                    } else {
                        AlertMessage.shared.showAlert(message: mobileWrongOTP.localizable)
                    }
                }
            }
        } else {
            AlertMessage.shared.showAlert(title: mobileAlert, message: mobilePleaseEnterValidInput)
        }

    }
    func timerSetup() {
        if let otpObj = UserPreference.shared.getOtpObj(keys: .forgotPass) {
            loginVM.mobileNumber = otpObj.number ?? ""
            loginVM.countryCode = otpObj.countryCode ?? ""
            
            let currentTime = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            
            if let savedTimeString = otpObj.totalTime,
               let savedTime = formatter.date(from: savedTimeString) {
                let difference = savedTime.timeIntervalSince(currentTime)
                if difference > 0 {
                    remainingTime = Int(difference)
                    Configuration.isForgotPassOtpSent = true
                    isResendOtp = true
                    isOtpSent = true
                    startCountdown()
                } else {
                    print("Saved time is expired")
                }
            } else {
                print("Failed to parse saved time")
            }
        }
        isOtpSent = Configuration.isForgotPassOtpSent
    }
    
    func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                isTimerFinish = false
                remainingTime -= 1
            } else {
                stopCountdown()
                UserPreference.shared.removeOtpObj(keys: .forgotPass)
            }
        }
    }

    func stopCountdown() {
        timer?.invalidate()
        timer = nil
        isTimerFinish = true
        
        remainingTime = Configuration.otpExpireTime
        if !enteredBG {
            isOtpSent.toggle()
        }
        Configuration.isForgotPassOtpSent = false
    }
    
    func checkUserValidation( completion: @escaping (Bool, String) -> Void) {
        var dict: [String: Any] = [:]
     
            dict = [
                "phone": $loginVM.mobileNumber.wrappedValue.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "phoneAreaCode": $loginVM.countryCode.wrappedValue.replacingOccurrences(of: "+", with: ""),
                "type": 2
            ]
        CustomLoader.show(autoHide: true)
            RestApi.fetchData(urlRequest: RegistrationRouter.checkPhoneValidation(dict: dict)) { (data: ApiResponseDataModel<String>) in
                if data.code == 0 {
                    completion(true, data.message)
                } else {
                    completion(false, data.message)
                }
            } failure: { err in
                debugPrint( "failure", err)
//                completion(false, "")
            }
        
    }
}
