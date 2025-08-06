//
//  SettingViewModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 12/9/23.
//

import Foundation

class SettingViewModel: ObservableObject {
    
    @Published var username: String = ""
    @Published var usernameValidate: Bool = false
    @Published var usernameValidateText: String = ""
    
    @Published var email: String = ""
    @Published var emailValidate: Bool = false
    @Published var emailValidateText: String = ""
    
    @Published var mobileNumber: String = ""
    @Published var countryCode: String = "+855"
    @Published var mobileNumberValidateText: String = ""
    @Published var mobileNumberValidate: Bool = false
    @Published var arrCountryCode: [CountryCodeModel] = []
    @Published var disableSaveBtn: Bool = false
    @Published var isFetchCountryCode: Bool = false
    
    func updateUserDataAPI(type: UserModifierType, completion: @escaping () -> Void) {
        switch type {
        case .username:
            if usernameValidate {
                print("fsdfsfsdfdsfsf")
                return
            }
        case .email:
            if emailValidate {
                return
            }
        case .mobile:
            if mobileNumberValidate {
                return
            }
        }
        
        let router = MemberApiRouter.updateUserInfo(
            email: email,
            memberAccount: username,
            phone: mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
            country: Int(countryCode.replacingOccurrences(of: "+", with: "")) ?? 855,
            type: type
        )
        RestApi.fetchData(urlRequest: router) { (res: ApiResponseDataModel<String?>) in
            if res.code == 0 {
                if var userData = UserDataManager.shared.getUserData() {
                    if type == .username {
                        userData.name = self.username
                    } else if type == .email {
                        userData.email = self.email
                    } else if type == .mobile {
                        userData.phone = self.mobileNumber
                        userData.phoneAreaCode = self.countryCode
                    }
                    UserDataManager.shared.saveUserData(loginData: userData)
                }
                completion()
                Toast.showPositiveMessage(message: res.message)
            } else {
                if type != .mobile {
                    Toast.showNegativeMessage(message: res.message)
                }
            }
        } failure: { err in
            debugPrint("failure", err.errorDescription)
        }
    }
    
    func checkUsername() {
        if username == UserDataManager.shared.getUserData()?.name {
            disableSaveBtn = true
            usernameValidate = false
            usernameValidateText = ""
        } else if username.count == 0 {
            disableSaveBtn = true
            usernameValidate = true
            usernameValidateText = mobileUsernameCannotBeEmpty
        } else if username.count < 6 || !username.isContainsLettersAndNumbers() {
            disableSaveBtn = true
            usernameValidate = true
            usernameValidateText = mobileUsername6To15LettersNumbers
        } else if !username.checkSpaceAndSpecialChars() {
            disableSaveBtn = true
            usernameValidate = true
            usernameValidateText = mobileUsernameContainsSpaceInvalidCharacters
        } else {
//            disableSaveBtn = false
//            usernameValidate = false
//            usernameValidateText = ""
            findAllUsername()
        }
    }    
   
    func checkPhone() {
        if mobileNumber == UserDataManager.shared.getUserData()?.phone && countryCode == UserDataManager.shared.getUserData()?.phoneAreaCode {
            disableSaveBtn = true
            mobileNumberValidate = false
            mobileNumberValidateText = ""
        } else if mobileNumber.count == 0 {
            disableSaveBtn = true
            mobileNumberValidate = true
            mobileNumberValidateText = mobilePleaseEnterPhoneNumber
        } else if mobileNumber.count < 6 || mobileNumber.count > 15 {
            disableSaveBtn = true
            mobileNumberValidate = true
            mobileNumberValidateText =  mobilePhoneNumberShouldBe6To15Digits
        } else {
            disableSaveBtn = false
            mobileNumberValidate = false
            mobileNumberValidateText = ""
//            usernameValidate = false
//            usernameValidateText = ""
//            findAllMobileNumbers()
        }
    }
//    func isValidPhoneNUmber(phoneNumber: String) -> (Bool) {
//        if phoneNumber.isEmpty {
//            mobileNumberValidateText = mobilePleaseEnterPhoneNumber
//            return false
//        } else if phoneNumber.count < 6 || phoneNumber.count > 15 {
//            mobileNumberValidateText = mobilePhoneNumberShouldBe6To15Digits
//            return false
//        }
//        return true
//    }
    
    func checkEmail() {
        if email == UserDataManager.shared.getUserData()?.email {
            disableSaveBtn = true
            emailValidate = false
            emailValidateText = ""
        } else if email.count == 0 {
            disableSaveBtn = true
            emailValidate = true
            emailValidateText = mobileEmailAddressCannotBeEmpty
        } else if !email.isValidEmail() {
            disableSaveBtn = true
            emailValidate = true
            emailValidateText = mobileEmailAddressIsInvalid
        } else {
            disableSaveBtn = false
            emailValidate = false
            emailValidateText = ""
        }
    }
    
    func findAllUsername() {
        var dict: [String: Any] = [:]
        dict = [
            "account": username,
            "type": 0
        ]
        RestApi.fetchData(urlRequest: RegistrationRouter.checkAccountValidation(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                self.disableSaveBtn = false
                self.usernameValidate = false
                self.usernameValidateText = ""
            } else {
                self.disableSaveBtn = true
                self.usernameValidate = true
                self.usernameValidateText = data.message
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    } 
    
    func findAllMobileNumbers(completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "phone": mobileNumber.replacingOccurrences(of: "^0+", with: "", options: .regularExpression),
            "phoneAreaCode": countryCode.replacingOccurrences(of: "+", with: ""),
            "type": 0
        ]
        RestApi.fetchData(urlRequest: RegistrationRouter.checkPhoneValidation(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                self.disableSaveBtn = false
                self.mobileNumberValidate = false
                self.mobileNumberValidateText = ""
                completion(true)
            } else {
                self.disableSaveBtn = true
                self.mobileNumberValidate = true
                self.mobileNumberValidateText = data.message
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
}

enum UserModifierType: String {
    case username = "mobile_username"
    case email = "mobile_email_address"
    case mobile = "mobile_mobile_number"
}
