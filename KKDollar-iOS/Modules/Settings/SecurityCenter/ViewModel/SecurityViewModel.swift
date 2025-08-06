//
//  SecurityViewModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 13/9/23.
//

import SwiftUI

class SecurityViewModel: ObservableObject {
    @Published var tabIndex: Int = 0
    
    @Published var oldPassWithdraw: String = ""
    @Published var oldPassWithdrawValidate: Bool = false
    @Published var oldPassWithdrawValidateText: String = ""
    
    @Published var newPassWithdraw: String = ""
    @Published var newPassWithdrawValidate: Bool = false
    @Published var newPassWithdrawValidateText: String = ""
    
    @Published var confirmPassWithdraw: String = ""
    @Published var confirmPassWithdrawValidate: Bool = false
    @Published var confirmPassWithdrawValidateText: String = ""
    
    @Published var oldPassLogin: String = ""
    @Published var oldPassLoginValidate: Bool = false
    @Published var oldPassLoginValidateText: String = ""
    
    @Published var newPassLogin: String = ""
    @Published var newPassLoginValidate: Bool = false
    @Published var newPassLoginValidateText: String = ""
    
    @Published var confirmPassLogin: String = ""
    @Published var confirmPassLoginValidate: Bool = false
    @Published var confirmPassLoginValidateText: String = ""
    
    @Published var isFirstUpdateWithdrawPass = false
    @Published var isLoading = false
    
    func clearWithdrawTextField() {
        oldPassWithdraw = ""
        newPassWithdraw = ""
        confirmPassWithdraw = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) { [self] in
            oldPassWithdrawValidate = false
            oldPassWithdrawValidateText = ""
            confirmPassWithdrawValidate = false
            confirmPassWithdrawValidateText = ""
            newPassWithdrawValidate = false
            newPassWithdrawValidateText = ""
        }
    }
    func clearLoginTextfield() {
        oldPassLogin = ""
        newPassLogin = ""
        confirmPassLogin = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now()+0.02) { [self] in
            oldPassLoginValidate = false
            oldPassLoginValidateText = ""
            confirmPassLoginValidate = false
            confirmPassLoginValidateText = ""
            newPassLoginValidate = false
            newPassLoginValidateText = ""
        }
    }
    
    func checkOldPassWithdraw() {
        if oldPassWithdraw.isEmpty {
            oldPassWithdrawValidate = true
            oldPassWithdrawValidateText = mobilePasswordRequired
        } else if oldPassWithdraw.count < 6 || !oldPassWithdraw.isContainsLettersAndNumbers() {
            oldPassWithdrawValidate = true
            oldPassWithdrawValidateText = mobileInvalidWithdrawPassword
        } else {
            oldPassWithdrawValidate = false
            oldPassWithdrawValidateText = ""
        }
    }
    
    func checkNewPassWithdraw() {
        if newPassWithdraw.isEmpty {
            newPassWithdrawValidate = true
            newPassWithdrawValidateText = mobilePasswordRequired
        } else if newPassWithdraw.count < 6 || !newPassWithdraw.isContainsLettersAndNumbers() {
            newPassWithdrawValidate = true
            newPassWithdrawValidateText = mobileInvalidWithdrawPassword
        } else {
            newPassWithdrawValidate = false
            newPassWithdrawValidateText = ""
        }
    }
    
    func checkconfirmPassWithdraw() {
        if confirmPassWithdraw.isEmpty {
            confirmPassWithdrawValidate = true
            confirmPassWithdrawValidateText = mobilePasswordRequired
        } else if confirmPassWithdraw.count < 6 || !confirmPassWithdraw.isContainsLettersAndNumbers() {
            confirmPassWithdrawValidate = true
            confirmPassWithdrawValidateText = mobileInvalidWithdrawPassword
        } else if newPassWithdraw != confirmPassWithdraw {
            confirmPassWithdrawValidate = true
            confirmPassWithdrawValidateText = mobilePasswordDoesNotMatch
        } else {
            confirmPassWithdrawValidate = false
            confirmPassWithdrawValidateText = ""
        }
    }
    
    func setWithdrawSetting(complation: @escaping (_ isSucess: Bool) -> Void) {
        checkOldPassWithdraw()
        checkNewPassWithdraw()
        checkconfirmPassWithdraw()
        if isFirstUpdateWithdrawPass {
            if newPassWithdrawValidate || confirmPassWithdrawValidate {
                return
            }
        } else {
            if oldPassWithdrawValidate || newPassWithdrawValidate || confirmPassWithdrawValidate {
                return
            }
        }
        CustomLoader.show(autoHide: true)
        let request = SecurityCenterRouter.withdrawSetting(old: oldPassWithdraw, new: newPassWithdraw, confirm: confirmPassWithdraw)
        RestApi.fetchData(urlRequest: request) { (res: ApiResponseDataModel<String?>) in
            CustomLoader.hide()
            if res.code == 0 {
                Toast.showPositiveMessage(message: res.message)
                complation(true)
            } else {
                Toast.showNegativeMessage(message: res.message)
            }
        } failure: { err in
            debugPrint("failure", err)
            CustomLoader.hide()
        }
    }
    
    func isFirstUpdateWithdrawPassword() {
        isLoading = true
        RestApi.fetchData(urlRequest: SecurityCenterRouter.isFirstUpdateWithdrawPassword) { (res: ApiResponseDataModel<SecurityCenterValidationModel>) in
            if res.code == 0 {
                if let datas = res.datas {
                    self.isFirstUpdateWithdrawPass = datas.isFirstUpdateWithdrawPassword ?? false
                }
                self.isLoading = false
            } else {
                self.isLoading = false
                Toast.showNegativeMessage(message: res.message)
            }
        } failure: { err in
            self.isLoading = false
            debugPrint("failure", err)
        }
    }
    
    func checkOldPassLogin() {
        if oldPassLogin.isEmpty {
            oldPassLoginValidate = true
            oldPassLoginValidateText = mobilePasswordRequired
        } else if oldPassLogin.count < 6 || !oldPassLogin.isContainsLettersAndNumbers() {
            oldPassLoginValidate = true
            oldPassLoginValidateText = mobilepassword6To15LettersNumbers
        } else {
            oldPassLoginValidate = false
            oldPassLoginValidateText = ""
        }
    }
    
    func checkNewPassLogin() {
        if newPassLogin.isEmpty {
            newPassLoginValidate = true
            newPassLoginValidateText = mobilePasswordRequired
        } else if newPassLogin.count < 6 || !newPassLogin.isContainsLettersAndNumbers() {
            newPassLoginValidate = true
            newPassLoginValidateText = mobilepassword6To15LettersNumbers
        } else {
            newPassLoginValidate = false
            newPassLoginValidateText = ""
        }
    }
    
    func checkConfirmPassLogin() {
        if confirmPassLogin.isEmpty {
            confirmPassLoginValidate = true
            confirmPassLoginValidateText = mobilePasswordRequired
        } else if confirmPassLogin.count < 6 || !confirmPassLogin.isContainsLettersAndNumbers() {
            confirmPassLoginValidate = true
            confirmPassLoginValidateText = mobilepassword6To15LettersNumbers
        } else if newPassLogin != confirmPassLogin {
            confirmPassLoginValidate = true
            confirmPassLoginValidateText = mobilePasswordDoesNotMatch
        } else {
            confirmPassLoginValidate = false
            confirmPassLoginValidateText = ""
        }
    }
    
    func setLoginPassword(completion: @escaping (_ isSucess: Bool) -> Void) {
        checkOldPassLogin()
        checkNewPassLogin()
        checkConfirmPassLogin()
        if oldPassLoginValidate || newPassLoginValidate || confirmPassLoginValidate {
            return
        }
        CustomLoader.show(autoHide: true)
        let request = SecurityCenterRouter.loginSetting(old: oldPassLogin, new: newPassLogin, confirm: confirmPassLogin)
        RestApi.fetchData(urlRequest: request) { (res: ApiResponseDataModel<String?>) in
            CustomLoader.hide()
            if res.code == 0 {
                Toast.showPositiveMessage(message: res.message)
                completion(true)
            } else {
                Toast.showNegativeMessage(message: res.message)
            }
        } failure: { err in
            debugPrint("failure", err)
            CustomLoader.hide()
        }
    }
}

struct SecurityCenterValidationModel: Codable {
    let isFirstUpdateWithdrawPassword: Bool?

    enum CodingKeys: String, CodingKey {
        case isFirstUpdateWithdrawPassword
    }
}
