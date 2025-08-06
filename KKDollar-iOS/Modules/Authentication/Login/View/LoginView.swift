//  LoginView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 11/8/23.
//

import SwiftUI
import Kingfisher
import Combine
enum LoginType: String {
    case accountPassword
    case phoneAndPassword
    case phoneAndVerification
}

enum LoginTypeUI: String {
    case accountLogin
    case phoneLogin
    case both
}
enum PhoneVerificationType: String {
    case password
    case sms
    case both
}
struct LoginView: View {
    @StateObject var viewModel = LoginViewModel()
    @StateObject var registerVM = RegistrationViewModel()
    @State var isSelectedRemeberAccPassword: Bool = false
    @State var isSelectedRemeberMobPassword: Bool = false
    @State var isRegisterOpen: Bool = false
    @State var isForgotPassOpen: Bool = false
    @State var enteredBG: Bool = false
    var isFromRegister: Bool = false
    var isFromRegisterForTypeSelection: Bool = false
    @State private var keyboardHeight: CGFloat = 0
    @State var isOtpSent: Bool = false
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @State var isShow = false
    @State var isResendOtp: Bool = false
    @State var isTimerFinish: Bool = false
    @State  var remainingTime: Int = Configuration.otpExpireTime
    @State var timer: Timer?
    @AppStorage("isAuthScreen") var isAuthScreen: Bool = false
    @Environment(\.scenePhase) var scenePhase
    var verificationButtonTitle: String {
           let minutes = remainingTime / 60
           let seconds = remainingTime % 60
           return String(format: "%02d:%02d", minutes, seconds)
       }
    var action: ((Bool) -> Void)?
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image("registerBGImg")
                    .resizable()
                    .scaledToFit()
                    .frame(width: UIScreen.main.bounds.width,
                           height: UIScreen.main.bounds.height - geo.safeAreaInsets.top)
                    .background(LinearGradient(colors: isDarkMode ? [Color(hex: "2F344B"), Color(hex: "131625"), Color(hex: "0F121D")] : [Color.white, Color.white],
                                               startPoint: .top,
                                               endPoint: .bottom))
                    .edgesIgnoringSafeArea([.leading, .trailing, .bottom])
                    .onTapGesture {Utilize.hideKeyboard()}
                VStack(spacing: 0) {
                    HStack {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) { Image("arrow_left")
                                .imageScale(.large)
                                .frame(width: 60, height: 40)
                        }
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
                            TextSwiftUI(
                                title: ((viewModel.isMobileLoginShow && viewModel.isAccountLoginShow) ? mobileLogin.localizable : (
                                    viewModel.isMobileLoginShow ? mobilePhoneLogin.localizable : mobileAccountLogin.localizable)), size: 24, color: .commonText, weight: .black)
                            .padding(.top, 20)
                            if viewModel.isMobileLoginShow && viewModel.isAccountLoginShow {
                                tabView
                            }
                            
                            if viewModel.loginType == .account {
                                withAnimation { accountRegisterView }
                            } else {
                                withAnimation {
                                    phoneRegisterView
                                        .onAppear {
                                            viewModel.isPhoneValidate = false
                                            viewModel.phoneNumberErrorText = ""
                                            viewModel.isOtpValid = false
                                            viewModel.isMobCaptchaValid = false
                                            viewModel.otpErrorText = ""
                                            viewModel.captchaErrorText = ""
                                        }
                                }
                            }
                                HStack {
                                    HStack {
                                        Button(action: {
                                            if viewModel.loginType == .account {
                                                isSelectedRemeberAccPassword.toggle()
                                            } else {
                                                isSelectedRemeberMobPassword.toggle()
                                            }
                                        }, label: {
                                            HStack {
                                                Image((isSelectedRemeberAccPassword && viewModel.loginType == .account) ||
                                                      (isSelectedRemeberMobPassword && viewModel.loginType == .phone) ? .checked : .checkBox)
                                                    .resizable()
                                                    .frame(width: 20, height: 20)
                                            }
                                        })
                                        
                                        Text(mobileRememberPassword.localizable)
                                            .font(.interRegular(size: 14))
                                            .foregroundColor(Color.commonText)
                                    }
                                    Spacer()
                                    if (viewModel.showPaaswordField || !viewModel.isShowOtpField()) || viewModel.loginType == .account {
                                        Button {
                                            isForgotPassOpen.toggle()
                                        } label: {
                                            TextSwiftUI(
                                                title: mobileForgetPassword.localizable,
                                                size: 14,
                                                color: .main,
                                                weight: .regular,
                                                isUnderline: true
                                            )
                                        }
                                    }
                                }
                            
                            CustomButton(title: mobileLogin.localizable, isOutline: false, font: .interSemiBold(size: 16), height: 46) {
                                self.login()
                            }
                            if UserPreference.shared.getRegisterStatus() {
                                HStack {
                                    TextSwiftUI(title: mobileDontHaveAccountYet.localizable, size: 14, color: Color.gray1, weight: .regular)
                                    NavigationLink(destination: RegistrationView(isFromLogin: true), isActive: $isRegisterOpen) {
                                        Button {
                                            if !isFromRegister {
                                                isRegisterOpen = true
                                            } else {
                                                presentationMode.wrappedValue.dismiss()
                                            }
                                        } label: {
                                            TextSwiftUI(title: mobileRegisterHere.localizable, size: 14, color: .main, weight: .regular, isUnderline: true)
                                        }
                                    }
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
                        .padding(.top, 32)
                        .frame(maxHeight: .infinity)
                    }
                    .padding(.bottom, keyboardHeight)
                    .onReceive(Publishers.keyboardHeight) { self.keyboardHeight = $0 }
                }
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                enteredBG = false
                timerSetup()
            } else if newPhase == .inactive {
                print("Inactive App")
            } else if newPhase == .background {
                viewModel.isSendOtp = false
                enteredBG = true
                stopCountdown()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now()+0.5) {
                // delay 0.5s due to TG UI loaded
                Configuration.isAutoLogout = false
            }
//            Configuration.isLogin = true\
            viewModel.isFetchCountryCode = false
            if !isFromRegister {
//                if Configuration.isShowRedEnvelopIc {
//                    Configuration.isShowRedEnvelopIc = false
//                }
                isAuthScreen = true
            }
            timerSetup()
//            Configuration.isShowRedEnvelopIc = false
            viewModel.showUIBaseOnSettings()
            if isFromRegisterForTypeSelection {
                if UserPreference.shared.getRegisterType() == .account && viewModel.isAccountLoginShow {
                    viewModel.loginType = .account
                    viewModel.isAccountLoginShow = true
                    viewModel.userName = UserPreference.shared.getOnlyUsername()
                    if !UserPreference.shared.getOnlyPhoneNumber().isEmpty {
                        viewModel.mobileNumber = UserPreference.shared.getOnlyPhoneNumber()
                    }
                } else {
                    if viewModel.isMobileLoginShow {
                        viewModel.loginType = .phone
                        viewModel.isMobileLoginShow = true
                        viewModel.mobileNumber = UserPreference.shared.getOnlyPhoneNumber()
                        viewModel.countryCode = UserPreference.shared.getOnlyCountryCode()
                        if !UserPreference.shared.getOnlyUsername().isEmpty {
                            viewModel.userName = UserPreference.shared.getOnlyUsername()
                        }
                    }
                }
            } else {
                viewModel.loginType = UserPreference.shared.getRegisterType() ?? .account
                if viewModel.loginType == .account {
                    viewModel.accPassword = UserPreference.shared.getOnlyUserAccPassword()
                    viewModel.userName = UserPreference.shared.getOnlyUsername()
                    isSelectedRemeberAccPassword = UserPreference.shared.getIsRememberPasswordForAcc()
                } else {
                    viewModel.mobileNumber = UserPreference.shared.getOnlyPhoneNumber()
                    viewModel.mobPassword = UserPreference.shared.getOnlyUserMobPassword()
                    isSelectedRemeberMobPassword = UserPreference.shared.getIsRememberPasswordForMobile()
                }
            }
            if viewModel.showMobileCaptchaField || viewModel.showAccCaptchaField {
                viewModel.getCaptcha()
            }

        }
        .onDisappear {
            if !isRegisterOpen && !isFromRegister && !isForgotPassOpen {
                isAuthScreen = false
            }
            stopCountdown()
        }
        // MARK: Removed as per requirement
//        .onChange(of: viewModel.mobileNumber) {_ in
//            if isTimerFinish {
//                isOtpSent = false
//                isResendOtp = false
//            }
//        } 
        
        .navigationBarHidden(true)
        .background(NavigationLink("", destination: ForgotPasswordView(), isActive: $isForgotPassOpen).hidden())
    }
    
    func timerSetup() {
        if let otpObj = UserPreference.shared.getOtpObj(keys: .login) {
            viewModel.mobileNumber = otpObj.number ?? ""
            viewModel.countryCode = otpObj.countryCode ?? ""
            
            let currentTime = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            
            if let savedTimeString = otpObj.totalTime,
               let savedTime = formatter.date(from: savedTimeString) {
                let difference = savedTime.timeIntervalSince(currentTime)
                if difference > 0 {
                    remainingTime = Int(difference)
                    Configuration.isLoginOtpSent = true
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
        isOtpSent = Configuration.isLoginOtpSent
    }
    
    func login() {
        Utilize.hideKeyboard()
        viewModel.validate()
//        if viewModel.loginType == .account {
//            viewModel.isUsernameValidate = viewModel.validateUsername(text: viewModel.userName)
//            viewModel.isPasswordValidate = viewModel.validatePasswords(text: viewModel.accPassword)
////            if viewModel.showAccCaptchaField {
////                viewModel.isAccCaptchaValidate = viewModel.validateCaptcha(text: viewModel.verificationCode)
////            }
//        } else {
//            viewModel.isPhoneValidate = viewModel.isValidPhoneNUmber(phoneNumber: viewModel.mobileNumber)
//            if viewModel.showPaaswordField {
//                viewModel.isPasswordValidate = viewModel.validatePasswords(text: viewModel.mobPassword)
//            }
////            if viewModel.showAccCaptchaField {
////                viewModel.isAccCaptchaValidate = viewModel.validateCaptcha(text: viewModel.verificationCode)
////            } 
//            if viewModel.showOtpField {
//                viewModel.isOtpValidate = viewModel.validateOtp()
//            }
//        }
//        if viewModel.mainValidation() {
        
        if viewModel.loginType == .account {
            if !viewModel.isAccountValidationFailed() {
                viewModel.login { isSuccess in
                    if isSuccess {
                        UserPreference.shared.setOnlyUsername(username: viewModel.userName)
                        UserPreference.shared.setRegisterType(type: .account)
                        Toast.showPositiveMessage(message: mobileLoginSuccessful.localizable)
                                         rememberPass()
                                         resetForm()
                        TGDataRepository.shared.wsLoginRequest()
                    }
                }
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobilePleaseEnterValidInput.localizable)
            }
        } else {
            if !viewModel.isPhoneValidationFailed() {
                viewModel.login { isSuccess in
                    if isSuccess {
                        UserPreference.shared.setOnlyPhoneNumber(phone: viewModel.mobileNumber)
                        UserPreference.shared.setRegisterType(type: .phone)
                        UserPreference.shared.setOnlyCountryCode(code: viewModel.countryCode)
                        Toast.showPositiveMessage(message: mobileLoginSuccessful.localizable)
                                         rememberPass()
                                         resetForm()
                        TGDataRepository.shared.wsLoginRequest()
                    }
                }
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobilePleaseEnterValidInput.localizable)
            }
        }
        
//            viewModel.login { isSuccess in
//                if isSuccess {
//                    if viewModel.loginType == .account {
//                        
//                    } else {
//                        if !registerVM.isPhoneValidationFailed() {
//                            UserPreference.shared.setOnlyPhoneNumber(phone: viewModel.mobileNumber)
//                            UserPreference.shared.setRegisterType(type: .phone)
//                            UserPreference.shared.setOnlyCountryCode(code: viewModel.countryCode)
//                        } else {
//                            AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobilePleaseEnterValidInput.localizable)
//                        }
//                    }
//                    Toast.showPositiveMessage(message: mobileLoginSuccessful.localizable)
//                    rememberPass()
//                    resetForm()
//                    
//                }
//            }
//        } else {
//            AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobilePleaseEnterValidInput.localizable)
//        }
    }
    
    func resetForm() {
        viewModel.userName = ""
        viewModel.accPassword = ""
        viewModel.mobPassword = ""
        viewModel.mobileNumber = ""
        viewModel.otp = ""
        viewModel.verificationCode = ""
        if isFromRegister {
            Utilize.popToRootView(animated: true)
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }
    
    func rememberPass() {
        if viewModel.loginType == .account && isSelectedRemeberAccPassword {
            UserPreference.shared.setOnlyUserAccPassword(pasword: viewModel.accPassword)
            UserPreference.shared.setIsRememberPasswordForAcc(isRemember: isSelectedRemeberAccPassword)
        } else if viewModel.loginType == .phone && isSelectedRemeberMobPassword {
            
            UserPreference.shared.setOnlyUserMobPassword(pasword: viewModel.mobPassword)
            UserPreference.shared.setIsRememberPasswordForMobile(isRemember: isSelectedRemeberMobPassword)
        } else if !isSelectedRemeberMobPassword || !isSelectedRemeberAccPassword {
            if viewModel.loginType == .account {
                UserPreference.shared.setOnlyUserAccPassword(pasword: "")
                UserPreference.shared.setIsRememberPasswordForAcc(isRemember: false)
            } else {
                UserPreference.shared.setOnlyUserMobPassword(pasword: "")
                UserPreference.shared.setIsRememberPasswordForMobile(isRemember: false)
            }
        }
    }
    
    func startCountdown() {
        timer?.invalidate()
        timer = nil
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if remainingTime > 0 {
                isTimerFinish = false
                remainingTime -= 1
            } else {
                stopCountdown()
                UserPreference.shared.removeOtpObj(keys: .login)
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
        Configuration.isLoginOtpSent = false
    }
}
