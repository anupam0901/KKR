//
//  RegistrationViewModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 17/08/23.
//

import Foundation
import SwiftUI
class RegistrationViewModel: ObservableObject, Identifiable {
    @Published var registrationSettings: RegistrationSettingsModel?
    @Published var isAccountRegisterShow: Bool = false
    @Published var isMobileRegisterShow: Bool = false
    @Published var showAccCaptchaField: Bool = false
    @Published var showMobileCaptchaField: Bool = false
    @Published var showPaaswordField: Bool = false
    @Published var showOtpField: Bool = false
    @Published var getCaptcha: Bool = false
    @Published var userName = ""
    @Published var accPassword = ""
    @Published var mobPassword = ""
    @Published var accConfirmPassword = ""
    @Published var mobConfirmPassword = ""
    @Published var otp = ""
    @Published var accCaptcha = ""
    @Published var mobCaptcha = ""
    @Published var mobileNumber = ""
    @Published var countryCode = "+855"
    @Published var captchaImage = ""
    @Published var confirmPasswordErrorText: String = ""
    @Published var passwordErrorText: String = ""
    @Published var usernameErrorText: String = ""
    @Published var captchaErrorText: String = ""
    @Published var phoneNumberErrorText: String = ""
    @Published var otpErrorText: String = ""
    @Published var isLoginOpen: Bool = false
    @Published var isLoginHereOpen: Bool = false
    @Published var isValidate: Bool = false
    @Published var isUsernameValidate: Bool = false
    @Published var isPhoneValidate: Bool = false
    @Published var isUsernameValid: Bool = false
    @Published var isEmailValid: Bool = false
    @Published var isPasswordValid: Bool = false
    @Published var isConfirmPasswordValid: Bool = false
    @Published var isOtpValid: Bool = false
    @Published var isAccCaptchaValid: Bool = false
    @Published var isMobCaptchaValid: Bool = false
    @Published var isSuuccessResponseValidation: Bool = false
    @Published var clickValidation: Bool = false
    @Published var settingAPI: Bool = false
    @Published var isSendOtp: Bool = true
    @Published var isLoadingCapcha: Bool = false
    @Published var isFetchCountryCode: Bool = false

    @Published var registerType: AuthenticationType = .both
    @Published var arrCountryCode: [CountryCodeModel] = []

    func showUIBaseOnSettings() {
        if let isMobRegisterShow = Configuration.authSettings?.mobileRegisterSwitch {
            self.isMobileRegisterShow = isMobRegisterShow
            if self.isMobileRegisterShow {
                self.registerType = .phone
            }
        }
        if let showAccountRegi = Configuration.authSettings?.accountSwitch {
            self.isAccountRegisterShow = showAccountRegi
            if self.isAccountRegisterShow {
                self.registerType = .account
            }
        }
        
        if let showAccCaptchaField = Configuration.authSettings?.accountVerificationCodeSwitch {
            self.showAccCaptchaField = showAccCaptchaField
        }
        if let showMobileCaptchaField = Configuration.authSettings?.verificationCodeSwitch {
            self.showMobileCaptchaField = showMobileCaptchaField
        }
        
        if let showPaaswordField = Configuration.authSettings?.passwordSwitch {
            self.showPaaswordField = showPaaswordField
        }
        
        if let showOtpField = Configuration.authSettings?.smsVerificationCodeSwitch {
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
    func sendOtp(completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "deviceId": Utilize.getDevideId(),
            "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
            "phone": mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
            "type": 1
        ]
        RestApi.fetchData(urlRequest: RegistrationRouter.sendOtp(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
            }
        } failure: { err in
            debugPrint("failure: \(err.errorDescription)")
            completion(false)
        }
    }
    
    func checkVerificationStatus(completion: @escaping (Bool) -> Void) {
        RestApi.fetchData(urlRequest: RegistrationRouter.checkVerificationUI) { (data: ApiResponseDataModel<Bool>) in
            if data.code == 0, let isVisibleUI = data.datas {
                completion(isVisibleUI)
            } else {
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(false)
        }
    }
    
    func getCaptcha(completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "deviceId": Utilize.getDevideId()
        ]
        self.isLoadingCapcha = true
        RestApi.fetchData(urlRequest: RegistrationRouter.getVerificationCode(dict: dict)) { (data: ApiResponseDataModel<String>) in
            self.isLoadingCapcha = false
            if data.code == 0 {
                if let datas = data.datas {
                    self.captchaImage = datas.replacingOccurrences(of: "data:image/png;base64,", with: "")
                }
                completion(true)
            } else {
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
            }
        } failure: { err in
            self.isLoadingCapcha = false
            debugPrint("failure", err)
            completion(false)
        }
    }
    
    func checkUserValidation( completion: @escaping (Bool, String) -> Void) {
        var dict: [String: Any] = [:]
        if registerType == .account {
            dict = [
                "account": userName,
                "type": 0
            ]
            RestApi.fetchData(urlRequest: RegistrationRouter.checkAccountValidation(dict: dict)) { (data: ApiResponseDataModel<String>) in
                if data.code == 0 {
                    self.isSuuccessResponseValidation = true
                    self.isUsernameValid = false
                    self.usernameErrorText = ""
                } else {
                    self.isSuuccessResponseValidation = false
                    self.isUsernameValid = true
                    self.usernameErrorText = data.message
                }
            } failure: { err in
                debugPrint("failure", err)
                completion(false, "")
            }
        } else {
            dict = [
                "phone": mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
                "type": 0
            ]
            CustomLoader.show(autoHide: true)
            RestApi.fetchData(urlRequest: RegistrationRouter.checkPhoneValidation(dict: dict)) { (data: ApiResponseDataModel<String>) in
                if data.code == 0 {
//                    self.isPhoneValidate = true
                    completion(true, data.message)
                } else {
//                    self.isPhoneValidate = false
                    completion(false, data.message)
                }
            } failure: { err in
                debugPrint("failure", err)
                completion(false, "")
            }
        }
    }

    func registerUser( completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        if registerType == .account {
            dict = [
                "registerType": 1,
                "deviceId": Utilize.getDevideId(),
                "account": userName,
                "password": accPassword,
                "confirmPassword": accConfirmPassword,
                "captcha": showAccCaptchaField ? accCaptcha : ""
            ]
        } else {
            dict = [
                "registerType": 2,
                "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
                "deviceId": Utilize.getDevideId(),
                "phone": mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
                "password": showPaaswordField || !isShowOtpField() ? mobPassword : "",
                "confirmPassword": showPaaswordField || !isShowOtpField() ? mobConfirmPassword : "",
                "validCode": isShowOtpField() ? otp : "",
                "captcha": showMobileCaptchaField ? mobCaptcha : ""
            ]
        }
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: RegistrationRouter.register(dict: dict)) { (data: ApiResponseDataModel<LoginModel>) in
            if data.code == 0, let userData = data.datas {
                UserDataManager.shared.saveUserTokenData(loginData: userData)                
                Configuration.isAutoLogout = false
//                Datamanager.shared.accessToken = userData.accessToken ?? ""
                Configuration.isLogin = true
                CustomLoader.hide()
                completion(true)
            } else {
                CustomLoader.hide()
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                completion(false)
            }
        } failure: { err in
            CustomLoader.hide()
            debugPrint("failure", err)
            completion(false)
        }
    }
    
    func getRegistrationSettings(success: @escaping () -> Void, failure: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: RegistrationRouter.getRegisterSettings) { (data: ApiResponseDataModel<RegistrationSettingsModel>) in
            if data.code == 0 {
                if let settings = data.datas {
                    self.registrationSettings = data.datas
                    Configuration.authSettings = settings
                    UserPreference.shared.setRegisterStatus(status: settings.isRegistrationAllowed ?? false)
                }
                success()
            } else {
                failure()
            }
        } failure: { err in
            self.isAccountRegisterShow = true
            self.isMobileRegisterShow = true
            debugPrint("failure", err)
            failure()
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
}

extension RegistrationViewModel {
    func checkUsername() {
      if userName.count == 0 {
          isUsernameValid = true
          self.isSuuccessResponseValidation = false
          usernameErrorText = mobileUsernameCannotBeEmpty
        } else if userName.count < 6 || !userName.isContainsLettersAndNumbers() {
       
            isUsernameValid = true
            self.isSuuccessResponseValidation = false
            usernameErrorText = mobileUsername6To15LettersNumbers
        } else if !userName.checkSpaceAndSpecialChars() {
         
            isUsernameValid = true
            self.isSuuccessResponseValidation = false
            usernameErrorText = mobileUsernameContainsSpaceInvalidCharacters
        } else {
//            disableSaveBtn = false
//            usernameValidate = false
//            usernameValidateText = ""
            checkUserValidation { _, _ in
                
            }
        }
    }
    func checkPass(text: String) {
        if text.isEmpty {
            isPasswordValid = true
            passwordErrorText = mobilePasswordRequired
        } else if text.count < 6 {
            isPasswordValid = true
            passwordErrorText = mobilepassword6To15LettersNumbers
        } else if !checkSpaceAndSpecialChars(text) {
            isPasswordValid = true
            passwordErrorText = mobilePasswordContainsSpaceAndInvalidCharacters
        } else if !containsLettersAndNumbersCombination(text) {
            isPasswordValid = true
            passwordErrorText = mobilePasswordMustContainLetterNumbers
        } else if registerType == .account {
            if !accConfirmPassword.isEmpty && accConfirmPassword != text {
                isConfirmPasswordValid = false
                isPasswordValid = true
                passwordErrorText = mobilePasswordDoesNotMatch
                confirmPasswordErrorText = ""
            } else {
                isConfirmPasswordValid = false
                confirmPasswordErrorText = ""
                isPasswordValid = false
                passwordErrorText = ""
            }
        } else if registerType == .phone {
            if !mobConfirmPassword.isEmpty && mobConfirmPassword != text {
                isConfirmPasswordValid = false
                isPasswordValid = true
                passwordErrorText = mobilePasswordDoesNotMatch
                confirmPasswordErrorText = ""
            } else {
                isConfirmPasswordValid = false
                confirmPasswordErrorText = ""
                isPasswordValid = false
                passwordErrorText = ""
            }
        } else {
            isPasswordValid = false
            passwordErrorText = ""
        }
    }
    
    func checkconfirmPass(text: String) {
        if text.isEmpty {
            isConfirmPasswordValid = true
            confirmPasswordErrorText = mobilePasswordRequired
        } else if text.count < 6 {
            isConfirmPasswordValid = true
            confirmPasswordErrorText = mobileConfirmPassword6To15LettersNumbers
        } else if !checkSpaceAndSpecialChars(text) {
            isConfirmPasswordValid = true
            confirmPasswordErrorText = mobilePasswordContainsSpaceAndInvalidCharacters
        } else if !containsLettersAndNumbersCombination(text) {
            isConfirmPasswordValid = true
            confirmPasswordErrorText = mobileConfirmPasswordMustContainLetterNumbers
        } else if registerType == .account {
            if !accPassword.isEmpty && accPassword != text {
                isConfirmPasswordValid = true
                isPasswordValid = false
                confirmPasswordErrorText = mobilePasswordDoesNotMatch
                passwordErrorText = ""
            } else {
                confirmPasswordErrorText = ""
                isConfirmPasswordValid = false
                isPasswordValid = false
                passwordErrorText = ""
            }
        } else if registerType == .phone {
            if !mobPassword.isEmpty && mobPassword != text {
                isConfirmPasswordValid = true
                isPasswordValid = false
                confirmPasswordErrorText = mobilePasswordDoesNotMatch
                passwordErrorText = ""
            } else {
                confirmPasswordErrorText = ""
                isConfirmPasswordValid = false
                isPasswordValid = false
                passwordErrorText = ""
            }
        } else {
            isConfirmPasswordValid = false
            confirmPasswordErrorText = ""
        }
    }
    
    func checkCaptcha(text: String) {
        if text.count == 0 {
            captchaErrorText = mobilePleaseEnterCaptcha
            if registerType == .account {
                isAccCaptchaValid = true
            } else {
                isMobCaptchaValid = true
            }
        } else if text.count < 6 {
            captchaErrorText = mobileCaptcha6LettersNumbers
            if registerType == .account {
                isAccCaptchaValid = true
            } else {
                isMobCaptchaValid = true
            }
         } else {
             if registerType == .account {
                 isAccCaptchaValid = false
             } else {
                 isMobCaptchaValid = false
             }
             captchaErrorText = ""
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
    
    private func checkSpaceAndSpecialChars(_ text: String) -> Bool {
        let regex = "^[a-zA-Z0-9]+$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
        return predicate.evaluate(with: text)
    }

    private func containsLettersAndNumbersCombination(_ text: String) -> Bool {
        let regex = "^(?=.*[a-zA-Z])(?=.*[0-9]).+$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
        return predicate.evaluate(with: text)
    }
    private func regexSpaceAndSpecialChar(_ username: String) -> Bool {
         let regex = "^[a-zA-Z0-9]+$"
         let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
         return predicate.evaluate(with: username)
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
    func resetValidationStates() {
         confirmPasswordErrorText = ""
         isValidate = true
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
    func validate() {
        if registerType == .account {
           checkUsername()
            checkPass(text: accPassword)
            checkconfirmPass(text: accConfirmPassword)
            if showAccCaptchaField {
                checkCaptcha(text: accCaptcha)
            }
        } else {
            checkPhone()
            if showPaaswordField || !isShowOtpField() {
                 checkPass(text: mobPassword)
                 checkconfirmPass(text: mobConfirmPassword)
            }
            if showMobileCaptchaField {
                 checkCaptcha(text: mobCaptcha)
            }
            if isShowOtpField() {
                 checkOtp()
            }
        }
    }
    
    func isAccountValidationFailed() -> Bool {
        if  isPasswordValid || isConfirmPasswordValid {
            return true
        }
        if showAccCaptchaField {
            if isAccCaptchaValid {
                return true
            }
        }
        if !isSuuccessResponseValidation {
            return true
        }
        return false
    }
    func isPhoneValidationFailed() -> Bool {
        if showPaaswordField || !isShowOtpField() {
            if isPasswordValid || isConfirmPasswordValid {
                return true
            }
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
    
    func resetForm() {
        userName = ""
        if !Configuration.isRegisterOtpSent {
            mobileNumber = ""
        }
        if registerType == .account {
            accPassword = ""
            accConfirmPassword = ""
        } else {
            mobPassword = ""
            mobConfirmPassword = ""
        }
        if showAccCaptchaField {
            accPassword = ""
        } else if showMobileCaptchaField {
            mobCaptcha = ""
        }
    }
    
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
}
