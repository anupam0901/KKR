//
//  RegistrationView.swift
//  eCom
//
//  Created by Bhadresh on 9/8/23.
//

import SwiftUI
import Kingfisher
import Combine
enum RegisterTypeUI: String {
    case password
    case verification
    case both
}

enum AuthenticationType: String {
    case account
    case phone
    case both
}

struct RegistrationView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var keyboardHeight: CGFloat = 0
    @State var isOtpSent: Bool = false
    @State private var isAccountRegister: Bool = false
    @State private var isLoginOpen: Bool = false
//    @State var verificationButtonTitle = "00:00"
    @StateObject var registerVM = RegistrationViewModel()
    @StateObject var loginVm = LoginViewModel()
    @State  var remainingTime: Int = Configuration.otpExpireTime 
    @State var timer: Timer?
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isAuthScreen") var isAuthScreen: Bool = false
    @State var enteredBG: Bool = false
    @State var isShow = false
    private let correctOTP = "123456"
    @State var isResendOtp: Bool = false
    @State var isTimerFinish: Bool = false
//    @SceneStorage("remainingTime") var remainingTime = Configuration.otpExpireTime
    @Environment(\.scenePhase) var scenePhase
    var isFromLogin = false
    var verificationButtonTitle: String {
           let minutes = remainingTime / 60
           let seconds = remainingTime % 60
           return String(format: "%02d:%02d", minutes, seconds)
       }
    // MARK: - View UI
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
                                title: (
                                    (registerVM.isMobileRegisterShow && registerVM.isAccountRegisterShow) ? mobileRegister.localizable : (
                                        registerVM.isMobileRegisterShow ? mobilePhoneRegistration.localizable : mobileAccountRegistration.localizable
                                    )
                                ),
                                size: 24,
                                color: .commonText,
                                weight: .black
                            )
                            .padding(.top, 20)
                            if registerVM.isAccountRegisterShow && registerVM.isMobileRegisterShow {
                                tabView
                            }
                            if registerVM.registerType == .account {
                                accountRegisterView
                                    .onAppear {
                                        registerVM.isPasswordValid = false
                                        registerVM.isConfirmPasswordValid = false
                                        registerVM.isUsernameValid = false
                                    }
                            } else {
                                phoneRegisterView
                                    .onAppear {
                                        registerVM.isPasswordValid = false
                                        registerVM.isConfirmPasswordValid = false
                                        registerVM.isUsernameValid = false
                                        registerVM.isPhoneValidate = false
                                        registerVM.phoneNumberErrorText = ""
                                        registerVM.isOtpValid = false
                                        registerVM.isMobCaptchaValid = false
                                        registerVM.otpErrorText = ""
                                        registerVM.captchaErrorText = ""
                                    }
                            }
                            
                            CustomButton(
                                title: mobileRegister.localizable,
                                isOutline: false,
                                font: .interSemiBold(size: 16),
                                height: 46
                            ) {
                                register()
                            }
                            
                            HStack {
                                TextSwiftUI(title: mobileAlreadyHaveAnAccount.localizable, size: 14, color: Color.gray1, weight: .regular)
                                
                                    Button {
                                        if !isFromLogin {
                                            isLoginOpen = true
                                        } else {
                                            presentationMode.wrappedValue.dismiss()
                                        }
                                    } label: {
                                        TextSwiftUI( title: mobileLoginHere.localizable, size: 14, color: .main, weight: .regular, isUnderline: true)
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
        // MARK: Removed as per requirement
//        .onChange(of: registerVM.mobileNumber) {_ in
//            if isTimerFinish {
//                isOtpSent = false
//                Configuration.isRegisterOtpSent = false
//                isResendOtp = false
//            }
//        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                print("Active")
                enteredBG = false
                timerSetup()
            } else if newPhase == .inactive {
                print("Inactive")
//                stopCountdown()
            } else if newPhase == .background {
                print("Background")
                enteredBG = true
                stopCountdown()
            }
        }
        .onAppear {
            timerSetup()
            if !isFromLogin {
                isAuthScreen = true
            }
            registerVM.resetForm()
            registerVM.showUIBaseOnSettings()
            registerVM.isFetchCountryCode = false
            if registerVM.showAccCaptchaField || registerVM.showMobileCaptchaField {
                registerVM.getCaptcha(completion: { success in
                    if success {
                    }
                })
            }
        }
        .onDisappear {
            if !isLoginOpen && !isFromLogin {
                isAuthScreen = false
            }
            stopCountdown()
        }
        .background( NavigationLink("", destination: LoginView(isFromRegister: true, isFromRegisterForTypeSelection: true), isActive: $isLoginOpen).hidden())
        .navigationBarHidden(true)
    }

    func timerSetup() {
        if let otpObj = UserPreference.shared.getOtpObj(keys: .register) {
            registerVM.mobileNumber = otpObj.number ?? ""
            registerVM.countryCode = otpObj.countryCode ?? ""
            
            let currentTime = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            
            if let savedTimeString = otpObj.totalTime,
               let savedTime = formatter.date(from: savedTimeString) {
                let difference = savedTime.timeIntervalSince(currentTime)
                if difference > 0 {
                    remainingTime = Int(difference)
                    Configuration.isRegisterOtpSent = true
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
        isOtpSent = Configuration.isRegisterOtpSent
    }

    // MARK: Register api call with whole logic
    func register() {
        print("ccccccc", registerVM.showPaaswordField)
        Utilize.hideKeyboard()
        registerVM.validate()
        if registerVM.registerType == .account {
            if !registerVM.isAccountValidationFailed() {
                registerVM.registerUser(completion: { success in
                    if success {
                        UserPreference.shared.setOnlyUsername(username: registerVM.userName)
                        UserPreference.shared.setRegisterType(type: .account)
//                                                 UserPreference.shared.setOnlyUserPassword(pasword: registerVM.accPassword)
                        Toast.showPositiveMessage(message: mobileRegistrationSuccessful.localizable)
                        UserDataManager.shared.presentLoginScreen = false
                        Utilize.popToRootView(animated: true)
                    }
                })
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobilePleaseEnterValidInput.localizable)
            }
        } else {
            if !registerVM.isPhoneValidationFailed() {
                if !registerVM.isShowOtpField() {
                    registerVM.checkUserValidation { success, msg in
                        if success {
                            registerVM.registerUser(completion: { success in
                                if success {
                                   
                                    UserPreference.shared.setOnlyPhoneNumber(phone: registerVM.mobileNumber)
                                    UserPreference.shared.setRegisterType(type: .phone)
                                    UserPreference.shared.setOnlyCountryCode(code: registerVM.countryCode)
                                    if registerVM.isPasswordValid {
//                                                                UserPreference.shared.setOnlyUserPassword(pasword: registerVM.mobPassword)
                                    }
                                    Toast.showPositiveMessage(message: mobileRegistrationSuccessful.localizable)
                                    UserDataManager.shared.presentLoginScreen = false
                                    Utilize.popToRootView(animated: true)
                                }
                            })
                        } else {
                            CustomLoader.hide()
                            AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: msg)
                        }
                    }
                } else {
                    registerVM.registerUser(completion: { success in
                        if success {
                            UserPreference.shared.setOnlyPhoneNumber(phone: registerVM.mobileNumber)
                            UserPreference.shared.setRegisterType(type: .phone)
                            UserPreference.shared.setOnlyCountryCode(code: registerVM.countryCode)
                            if registerVM.isPasswordValid {
//                                                        UserPreference.shared.setOnlyUserPassword(pasword: registerVM.mobPassword)
                            }
                            Toast.showPositiveMessage(message: mobileRegistrationSuccessful.localizable)
                            UserDataManager.shared.presentLoginScreen = false
                            Utilize.popToRootView(animated: true)
                        }
                    })
                }
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: mobilePleaseEnterValidInput.localizable)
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
                UserPreference.shared.removeOtpObj(keys: .register)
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
            Configuration.isRegisterOtpSent = false
    }
}

struct PasswordTFVeiw: View {
    @Binding var password: String
    var placeHolder: String
    @Binding var isValidate: Bool
    @Binding var errMsg: String
    var onTextChange: ((String) -> Void)
    var body: some View {
        CustomTextFieldAnimation(text: $password, 
//                                 successResponse: .constant(false),
                                 placeHolder: placeHolder,
                                 fieldType: .password,
                                 isStarMark: true,
                                 leadingIcon: .lock, // will replace with new one
                                 errorMessageText: errMsg.localizable,
                                 minCharacterLimit: 6,
                                 maxCharacterLimit: 15,
                                 isValidate: $isValidate,
                                 content: EmptyView()) { err in
            onTextChange(err)
        }
    }
}
extension Publishers {
    static var keyboardHeight: AnyPublisher<CGFloat, Never> {
        let willShow = NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
            .map { $0.keyboardHeight }
        
        let willHide = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
            .map { _ in CGFloat(0) }
        
        return MergeMany(willShow, willHide)
            .eraseToAnyPublisher()
    }
}

extension Notification {
    var keyboardHeight: CGFloat {
        (userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height ?? 0
    }
}
