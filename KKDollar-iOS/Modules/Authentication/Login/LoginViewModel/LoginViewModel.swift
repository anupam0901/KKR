//
//  LoginViewModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 17/08/23.
//

import Foundation
class LoginViewModel: ObservableObject, Identifiable {
    @Published var loginType: AuthenticationType = .account
    @Published var isAccountLoginShow: Bool = false
    @Published var isMobileLoginShow: Bool = false
    @Published var userName = ""
    @Published var accPassword = ""
    @Published var mobPassword = ""
    @Published var verificationCode = ""
    @Published var otp = ""
    @Published var mobileNumber = ""
    @Published var countryCode = "+855"
    @Published var captchaImage = ""
    @Published var passwordErrorText: String = ""
    @Published var usernameErrorText: String = ""
    @Published var captchaErrorText: String = ""
    @Published var otpErrorText: String = ""
    @Published var phoneNumberErrorText: String = ""
    @Published var isValidate: Bool = false
    @Published var showAccCaptchaField: Bool = false
    @Published var showMobileCaptchaField: Bool = false
    @Published var showPaaswordField: Bool = false
    @Published var showOtpField: Bool = false
    @Published var isUsernameValidate: Bool = false
    @Published var isPhoneValidate: Bool = false
    @Published var isuserNameValidate: Bool = false
    @Published var isPasswordValidate: Bool = false
    @Published var isConfirmPassValidate: Bool = false
    @Published var isOtpValidate: Bool = false
    @Published var isAccCaptchaValidate: Bool = false
    @Published var isMobCaptchaValidate: Bool = false
    @Published var clickValidate: Bool = false
    @Published var navigateToResetpass: Bool = false
    @Published var isOtpValid: Bool = false
    
    @Published var isLoadingCapcha: Bool = false
    @Published var isFetchCountryCode: Bool = false
    @Published var isAccCaptchaValid: Bool = false
    @Published var isMobCaptchaValid: Bool = false
    @Published var isSendOtp: Bool = true
    @Published var isSendOtpForgotPass: Bool = true

    @Published var arrCountryCode: [CountryCodeModel] = []
    init() {
        showUIBaseOnSettings()
    }
    func showUIBaseOnSettings() {
//        print("Configuratioin from Login view Model", Configuration.authSettings)
        if let isMobLoginShow = Configuration.authSettings?.mobileLoginActive {
                self.isMobileLoginShow = isMobLoginShow
                if self.isMobileLoginShow {
                    self.loginType = .phone
                }
        }
        if let showAccountLogin = Configuration.authSettings?.accountLoginActive {
            self.isAccountLoginShow = showAccountLogin
            if self.isAccountLoginShow {
                self.loginType = .account
            }
        }
        
        if let showAccCaptchaField = Configuration.authSettings?.accountLoginVerification {
            self.showAccCaptchaField = showAccCaptchaField
        }
        
        if let showMobileCaptchaField = Configuration.authSettings?.mobileLoginGraphics {
            self.showMobileCaptchaField = showMobileCaptchaField
        }
        
        if let showPaaswordField = Configuration.authSettings?.mobileLoginPassword {
            self.showPaaswordField = showPaaswordField
        }
        
        if let showOtpField = Configuration.authSettings?.mobileLoginVerification {
            self.showOtpField = showOtpField
        }
    }
    func isShowOtpField() -> Bool {
        if showOtpField && isSendOtp {
            return true
        } else {
            return false
        }
    }
    func login(completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        if self.loginType == .account {
            dict = [
                "loginType": 1,
                "deviceId": Utilize.getDevideId(),
                "grantType": "password",
                "username": self.userName,
                "password": self.accPassword,
                "captcha": self.showAccCaptchaField ? self.verificationCode : "",
                "deviceManufacturer": "iPhone",
                "deviceModel": Utilize.getDevideName(),
                "systemVersionNumber": Utilize.getDevideVersion()
            ]
        } else {
            dict = [
                "loginType": 2,
                "phoneAreaCode": self.countryCode.replacingOccurrences(of: "+", with: ""),
                "deviceId": Utilize.getDevideId(),
                "phone": self.mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "password": self.showPaaswordField || !isShowOtpField() ? self.mobPassword : "",
                "validCode": self.isShowOtpField() ? self.otp : "",
                "captcha": self.showMobileCaptchaField ? self.verificationCode : "",
                "deviceManufacturer": "iPhone",
                "deviceModel": Utilize.getDevideName(),
                "systemVersionNumber": Utilize.getDevideVersion()
            ]
            
            if self.showPaaswordField || !isShowOtpField() {
                dict["grantType"] = "mobile_password"
            } else if self.isShowOtpField() {
                dict["grantType"] = "mobile_valid_code"
                
            }
        }
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: LoginRouter.loginUser(dict: dict)) { (data: ApiResponseDataModel<LoginModel>) in
            if data.code == 0, let userData = data.datas {
                UserDataManager.shared.saveUserTokenData(loginData: userData)
                Configuration.isAutoLogout = false
//                Datamanager.shared.accessToken = userData.accessToken ?? ""
                completion(true)
                CustomLoader.hide()
            } else {
                CustomLoader.hide()
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
              
            }
        } failure: { _ in
            CustomLoader.hide()
            completion(false)
        }
    }
    
    func getCaptcha() {
        var dict: [String: Any] = [:]
            dict = [
                "deviceId": Utilize.getDevideId() 
            ]
        self.isLoadingCapcha = true
        RestApi.fetchData(urlRequest: LoginRouter.getCaptcha(dict: dict)) { (data: ApiResponseDataModel<String>) in
            self.isLoadingCapcha = false
            if data.code == 0 {
                if let datas = data.datas {
                    self.captchaImage = datas.replacingOccurrences(of: "data:image/png;base64,", with: "")
                }
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
            }
        } failure: { err in
            self.isLoadingCapcha = false
            debugPrint("failure", err)
        }
    }  
    
    func forgotPassword(param: [String: Any], completion: @escaping (Bool) -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: LoginRouter.forgotPassword(dict: param)) { (data: ApiResponseDataModel<Bool>) in
            if data.code == 0 {
                self.navigateToResetpass = data.datas ?? false
                completion(true)
                CustomLoader.hide()
            } else {
                CustomLoader.hide()
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
            }
        } failure: { err in
            completion(false)
            CustomLoader.hide()
            debugPrint("failure", err)
        }
    } 
    
    func resetPassword(param: [String: Any], completion: @escaping (Bool) -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: LoginRouter.resetPassword(dict: param)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
                CustomLoader.hide()
            } else {
                CustomLoader.hide()
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
            }
        } failure: { err in
            completion(false)
            CustomLoader.hide()
            debugPrint("failure", err)
        }
    }
    
    func checkUserValidation( completion: @escaping (Bool, String) -> Void) {
        var dict: [String: Any] = [:]
        if loginType == .account {
            dict = [
                "account": userName,
                "type": 1
            ]
            RestApi.fetchData(urlRequest: RegistrationRouter.checkAccountValidation(dict: dict)) { (data: ApiResponseDataModel<String>) in
                if data.code == 0 {
                    completion(true, data.message)
                } else {
                    completion(false, data.message)
                }
            } failure: { err in
                debugPrint("failure", err)
                completion(false, "")
            }
        } else {
            dict = [
                "phone": mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
                "type": 1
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
                completion(false, "")
            }
        }
    }

    func sendOtp(mobile: String, type: Int, completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
            dict = [
                "deviceId": Utilize.getDevideId(),
                "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
                "phone": mobile.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "type": type
            ]
      
        RestApi.fetchData(urlRequest: RegistrationRouter.sendOtp(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
            }
        } failure: { err in
            
            debugPrint("failure: ", err)
            completion(false)
        }
    }
    
    func getVerificationCode(dict: [String: Any], completion: @escaping (Bool) -> Void) {
        RestApi.fetchData(urlRequest: RegistrationRouter.getVerificationCode(dict: dict)) { (data: ApiResponseDataModel<Bool>) in
            if data.code == 0 {
                Toast.showPositiveMessage(message: "verification_code_was_sent".localizable)
                completion(true)
            } else {
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(false)
        }
    }
    func getCountryCode(completion: @escaping () -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: RegistrationRouter.getCountryCode) { (data: ApiResponseDataModel<[CountryCodeModel]>) in
            if data.code == 0 {
                if let codes = data.datas {
                    self.arrCountryCode = codes
                    self.isFetchCountryCode = true
                    CustomLoader.hide()
                    completion()
                }
            } else {
                CustomLoader.hide()
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                self.arrCountryCode = []
                self.isFetchCountryCode = false
                completion()
            }
        } failure: { err in
            debugPrint("failure", err)
            CustomLoader.hide()
            self.arrCountryCode = []
            self.isFetchCountryCode = false
            completion()
        }
    }
    
    private func regexSpaceAndSpecialChar(_ username: String) -> Bool {
         let regex = "^[a-zA-Z0-9]+$"
         let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
         return predicate.evaluate(with: username)
     }
//    
//    func validatePasswords(text: String) -> Bool {
//        if text.count == 0 {
//            passwordErrorText = mobilePleaseEnterPassword
//            return false
//        } else if !regexSpaceAndSpecialChar(text) {
//            passwordErrorText = mobilePasswordContainsSpaceAndInvalidCharacters
//            return false
//        } else if text.count < 6 {
//            passwordErrorText = mobilepassword6To15LettersNumbers
//            return false
//        }
//        return true
//    }
//   
    func checkCaptcha(text: String) {
        if text.count == 0 {
            captchaErrorText = mobilePleaseEnterCaptcha
            if loginType == .account {
                isAccCaptchaValid = true
            } else {
                isMobCaptchaValid = true
            }
        } else if text.count < 6 {
            captchaErrorText = mobileCaptcha6LettersNumbers
            if loginType == .account {
                isAccCaptchaValid = true
            } else {
                isMobCaptchaValid = true
            }
         } else {
             if loginType == .account {
                 isAccCaptchaValid = false
             } else {
                 isMobCaptchaValid = false
             }
             captchaErrorText = ""
        }
    }
    
    func validateOtp() -> Bool {
        if otp.count == 0 {
            otpErrorText = mobilePleaseEnterOTP
            return false
        } else if otp.count < 6 {
            otpErrorText = mobilePleaseEnterAtleast6Digits
            return false
        }
        return true
    }

    func isValidPhoneNUmber(phoneNumber: String) -> (Bool) {
        if phoneNumber.isEmpty {
            phoneNumberErrorText = mobilePleaseEnterPhoneNumber
            return false
        } else if phoneNumber.count < 6 || phoneNumber.count > 15 {
            phoneNumberErrorText = mobilePhoneNumberShouldBe6To15Digits
            return false
        }
        return true
    }
    
}

extension LoginViewModel {
   
//    func mainValidation() -> Bool {
//        if loginType == .account {
//            isValidate = isuserNameValidate
//            isValidate = isPasswordValidate
//            
//            if showAccCaptchaField {
//                isValidate = isAccCaptchaValidate
//            }
//            return isValidate
//        } else {
//            isValidate = isPhoneValidate
//            
//            if showMobileCaptchaField {
//                isValidate = isMobCaptchaValidate
//            }
//            
//            if showOtpField {
//                isValidate = isOtpValidate
//            }
//            if showPaaswordField {
//                isValidate = isPasswordValidate
//            }
//            return isValidate
//        }
//    }
    func checkPhone() {
       if mobileNumber.count == 0 {
          isPhoneValidate = true
            phoneNumberErrorText = mobilePleaseEnterPhoneNumber
        } else if mobileNumber.count < 6 || mobileNumber.count > 15 {
            isPhoneValidate = true
            phoneNumberErrorText =  mobilePhoneNumberShouldBe6To15Digits
        } else {
            isPhoneValidate = false
            phoneNumberErrorText = ""
//            usernameValidate = false
//            usernameValidateText = ""
//            findAllMobileNumbers()
        }
    }
    
    func checkOtp() {
        if otp.count == 0 {
            otpErrorText = mobilePleaseEnterOTP
          isOtpValid = true
        } else if otp.count < 6 {
            otpErrorText = mobileOtpShouldBeLengthDigit
            isOtpValid = true
         } else {
             isOtpValid = false
             otpErrorText = ""
        }
    }
    
    func validate() {
        if loginType == .account {
            checkUsername()
            validatePasswords(text: accPassword)
            if showAccCaptchaField {
                checkCaptcha(text: verificationCode)
            }
        } else {
            checkPhone()
            if showPaaswordField || !isShowOtpField() {
                validatePasswords(text: mobPassword)
            }
            if showMobileCaptchaField {
                 checkCaptcha(text: verificationCode)
            }
            if isShowOtpField() {
                 checkOtp()
            }
        }
    }
    
    func checkUsername() {
      if userName.count == 0 {
          isUsernameValidate = true
          usernameErrorText = mobileUsernameCannotBeEmpty
        } else if userName.count < 6 || !userName.isContainsLettersAndNumbers() {
       
            isUsernameValidate = true
            usernameErrorText = mobileUsername6To15LettersNumbers
        } else if !userName.checkSpaceAndSpecialChars() {
         
            isUsernameValidate = true
            usernameErrorText = mobileUsernameContainsSpaceInvalidCharacters
        } else {
            isUsernameValidate = false
            usernameErrorText = ""
        }
    }
    
    func isAccountValidationFailed() -> Bool {
        if  isPasswordValidate {
            return true
        }

        if showAccCaptchaField {
            if isAccCaptchaValid {
                return true
            }
        }
        if isUsernameValidate {
            return true
        }
        return false
    }
    func isPhoneValidationFailed() -> Bool {
        if showPaaswordField || !isShowOtpField() {
            if isPasswordValidate {
                return true
            }
        }
        if isPhoneValidate {
            return true
        }
        if showMobileCaptchaField {
            if isMobCaptchaValid {
                return true
            }
        }
        
        if isShowOtpField() {
            if isOtpValid {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: otpErrorText.localizable)
                return true
            }
        }
        return false
    }
    
    func validatePasswords(text: String) {
        if text.isEmpty {
            isPasswordValidate = true
            passwordErrorText = mobilePleaseEnterPassword
        } else if text.count < 6 {
            isPasswordValidate = true
            passwordErrorText = mobilepassword6To15LettersNumbers
        } else if !regexSpaceAndSpecialChar(text) {
            passwordErrorText = mobilePasswordContainsSpaceAndInvalidCharacters
            isPasswordValidate = true
        } else {
            isPasswordValidate = false
            passwordErrorText = ""
        }
    }
}
