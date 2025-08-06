//
//  WithdrawViewModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 19/9/23.
//

import Foundation

class WithdrawViewModel: ObservableObject {
    @Published var userBankList: [UserBankCardModel]?
    @Published var eligibleWithdrawAmount = UserDataManager.shared.getUserMoney()?.drawMoney ?? "0"
    @Published var unfinishedTurnover = UserDataManager.shared.getUserMoney()?.unfinshTurnover ?? "0.0"
    @Published var withdrawAmount = ""
    @Published var bankId = 0
    @Published var withdrawAcc = ""
    @Published var withdrawPassword = ""
    @Published var bankCardList: UserBankCardModel?
    @Published var isPopup = false
    @Published var bankCardIndex = 0
    @Published var bankName = ""
    @Published var withdrawPasswordErrorText = ""
    @Published var withdrawAmountErrorText = ""
    @Published var cardHolderNameValidate: Bool = false
    @Published var bankNameValidate: Bool = false
    @Published var withdrawAmountValidate: Bool = false
    @Published var withdrawPasswordValidate: Bool = false
    @Published var bankAccValidate: Bool = false
    @Published var isWithDraw: Bool = false
    
    // MARK: Crypto
    @Published var userCurrrencyList: [String] = []
    @Published var userVirtualCoinList: [UserVirtualCoinModel]?
    @Published var selectedUserVirtualCoin: UserVirtualCoinModel?
    @Published var currencyUserTf = ""
    @Published var addressUserTf = ""
    
    @Published var showCurrencyDropDown: Bool = false
    @Published var showProtocolDropDown: Bool = false
    
    @Published var isLoadingWithdraw: Bool = false
    @Published var isFetched: Bool = false
    @Published var isLoadingCrypto: Bool = false
    
    func showPlaceHolderWithdraw() -> String {
        let min = Int(Double(Configuration.withdrawalMinMoney) ?? 0.0)
        let max = Int(Double(Configuration.withdrawalMaxMoney) ?? 0.0)
            return "\(mobileWithdrawalAmount.localizable) (\(mobileMin.localizable) \(min) - \(mobileMax.localizable) \(max))"
    }
    
    func resetManualWithdrawField() {
        withdrawAmount = ""
        withdrawPassword = ""
        bankName = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02, execute: {
            self.withdrawAmountValidate = false
            self.withdrawPasswordValidate = false
        })
    }
    
    func resetCryptoWithdrawField() {
        currencyUserTf = ""
        addressUserTf = ""
        selectedUserVirtualCoin = nil
        withdrawAmount = ""
        withdrawPassword = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02, execute: {
            self.withdrawAmountValidate = false
            self.withdrawPasswordValidate = false
        })
    }
    
    func getUserBankCardWithDrawList(completion: @escaping () -> Void) {
        if UserDataManager.shared.isUserLoggedIn() {
            RestApi.fetchData(urlRequest: BankCardRouter.getUserBankList) { (res: ApiResponseDataModel<[UserBankCardModel]>) in
                if let datas = res.datas {
                    self.userBankList = datas
                    Configuration.maxbankCardLimit = self.userBankList?.count ?? 0
                } else {
                    self.userBankList = []
                }
                completion()
//                self.setWithdrawDefaultbank(data: model)
            } failure: { backendError in
                debugPrint(backendError.errorDescription)
                self.userBankList = []
                completion()
            }
        }
    }
    
    func requestWithdraw(completion: @escaping (Bool) -> Void) {
        let dict: [String: Any] = [
            "money": withdrawAmount,
            "bankId": bankId,
            "withdrawPwd": withdrawPassword,
            "isOnline": 1
        ]
        
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: WithdrawRouter.withdraw(dict: dict)) { (data: ApiResponseDataModel<Int>) in
            if data.code == 0 {
                Toast.showPositiveMessage(message: mobileWithdrawSuccessfully.localizable)
                completion(true)
            } else {
                Toast.showNegativeMessage(message: "\(data.message)")
                completion(false)
            }
            CustomLoader.hide()
        } failure: { backendError in
            completion(false)
            CustomLoader.hide()
            debugPrint(backendError.errorDescription)
        }
    }
    
    func validatePasswords() {
        if withdrawPassword.isEmpty {
            withdrawPasswordValidate = true
            withdrawPasswordErrorText = mobilePleaseEnterWithdrawalPassword
        } else if withdrawPassword.count < 6 || !withdrawPassword.isContainsLettersAndNumbers() {
            withdrawPasswordValidate = true
            withdrawPasswordErrorText = mobileInvalidWithdrawPassword
        } else {
            withdrawPasswordValidate = false
            withdrawPasswordErrorText = ""
        }
    }
    func validateWithdrawAmount() {
        let amount = Double(withdrawAmount) ?? 0
        let min = Double(Configuration.withdrawalMinMoney)
        let max = Double(Configuration.withdrawalMaxMoney)
        if min == 0 && max == 0 || amount <= 0 {
            withdrawAmountValidate = true
            withdrawAmountErrorText = mobileInvalidWithdrawAmount
        } else if amount < min ?? 0.0 || amount > max ?? 0.0 || amount <= 0 {
             withdrawAmountValidate = true
             withdrawAmountErrorText = mobileInvalidWithdrawAmount
         } else if withdrawAmount.isEmpty {
             withdrawAmountValidate = true
             withdrawAmountErrorText = mobileWtihdrawAmountCannotBeEmpty
         } else {
             withdrawAmountValidate = false
             withdrawAmountErrorText = ""
        }
    }
    
    func disableButtonManualWithdraw() -> Bool {
        if Double(eligibleWithdrawAmount) == 0 || 
            withdrawAmount.isEmpty || withdrawAmountValidate ||
            withdrawPassword.isEmpty || withdrawPasswordValidate ||
            bankName.isEmpty {
            return true
        } else {
            return false
        }
    }
    
    func getBankCardWithDrawList() {
        if UserDataManager.shared.isUserLoggedIn() {
            RestApi.fetchData(urlRequest: BankCardRouter.getBankCardList) { (model: UserBankCardModel) in
                self.bankCardList = model
//                self.setWithdrawDefaultbank(data: model)
            } failure: { backendError in
                debugPrint(backendError.errorDescription)
            }
        }
    }
    
    func getUserVirtualCoinlist(completion: @escaping () -> Void) {
        isLoadingCrypto = true
        RestApi.fetchData(urlRequest: WithdrawRouter.getUserVirtualCoinlist) { (res: ApiResponseDataModel<[UserVirtualCoinModel]>) in
            if let datas = res.datas {
                self.userVirtualCoinList = datas
                self.isLoadingCrypto = false
                _ = datas.filter { coin in
                    guard let coinName = coin.coinName, coinName.count > 0   else {
                            return false // Skip if coinName is nil
                        }
                    if self.userCurrrencyList.contains(coin.coinName ?? "") {
                        return false
                    } else {
                        self.userCurrrencyList.append(coin.coinName ?? "")
                        return true
                    }
                }
            }
            completion()
        } failure: { err in
            debugPrint("failure", err)
            self.isLoadingCrypto = false
            completion()
        }
    }

    func onSubmitCryptoWithdraw(completion: @escaping (Bool) -> Void) {
        let dict: [String: Any] = [
            "walletAddressId": selectedUserVirtualCoin?.id ?? 0,
            "money": withdrawAmount,
            "withdrawPwd": withdrawPassword,
            "isOnline": 1
        ]
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: WithdrawRouter.submitCryptoWithdraw(dict: dict)) { (data: ApiResponseDataModel<String?>) in
            if data.code == 0 {
                Toast.showPositiveMessage(message: mobileWithdrawSuccessfully.localizable)
                completion(true)
            } else {
                Toast.showNegativeMessage(message: "\(data.message)")
                completion(false)
            }
            CustomLoader.hide()
        } failure: { err in
            completion(false)
            CustomLoader.hide()
            debugPrint("failure", err)
        }
    }
    
    func disableButtonCryptoWithdraw() -> Bool {
        if Double(eligibleWithdrawAmount) == 0 ||
            addressUserTf.isEmpty ||
            withdrawAmount.isEmpty || withdrawAmountValidate ||
            withdrawPassword.isEmpty || withdrawPasswordValidate {
            return true
        } else {
            return false
        }
    }
}
