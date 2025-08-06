//
//  BankCardViewModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 15/9/23.
//

import Foundation

class BankCardViewModel: ObservableObject {
    @Published var userBankList: [UserBankCardModel]?
    @Published var bankCardList: [BankCard]?
    @Published var cardHolderName = ""
    @Published var bankName = ""
    @Published var bankId = 0
    @Published var bankCardNumber = ""
    @Published var accountOpenAddress = ""
    @Published var image = UIImage()
    @Published var fileName = ""
    @Published var paymentCode = ""    
    @Published var editBankCard: UserBankCardModel? // for store the selected bank card to edit
    
    @Published var cardHolderNameValidate: Bool = false
    @Published var cardHolderNameValidateText: String = ""
    
    @Published var bankNameValidate: Bool = false
    @Published var bankNameValidateText: String = ""
    @Published var userData: UserInfoDataModel?
    @Published var bankCardNumberValidate: Bool = false
    @Published var bankCardNumberValidateText: String = ""
    
    @Published var accountOpenAddressValidate: Bool = false
    @Published var accountOpenAddressValidateText: String = ""
    
    @Published var paymentCodeValidate: Bool = false
    @Published var paymentCodeValidateText: String = ""
    
    @Published var isLoading: Bool = false
    @Published var isFetched: Bool = false
    
    func getUserBankCardWithDrawList() {
        if UserDataManager.shared.isUserLoggedIn() {
            isLoading = true
            RestApi.fetchData(urlRequest: BankCardRouter.getUserBankList) { (res: ApiResponseDataModel<[UserBankCardModel]>) in
                if let datas = res.datas {
                    self.userBankList = datas
                    Configuration.maxbankCardLimit = self.userBankList?.count ?? 0
                    self.isLoading = false
                } else {
                    self.userBankList = []
                    self.isLoading = false
                }
//                self.setWithdrawDefaultbank(data: model)
            } failure: { backendError in
                debugPrint(backendError.errorDescription)
                self.userBankList = []
                self.isLoading = false
            }
        }
    }
    
    func getBankCardList() {
        RestApi.fetchData(urlRequest: BankCardRouter.getBankCardList) { (res: ApiResponseDataModel<[BankCard]>) in
            if let datas = res.datas {
                self.bankCardList = datas
            }
        } failure: { backendError in
            debugPrint(backendError.errorDescription)
        }
    }
    
    func checkCardHolderName() {
        if cardHolderName.isEmpty {
            cardHolderNameValidate = true
            cardHolderNameValidateText = mobileAccountHolderNameCannotBeEmpty
        } else if cardHolderName.isContainNumber() || !cardHolderName.checkInput(InputAllow.khmerEnglishChinaCharacters.rawValue) {
            cardHolderNameValidate = true
            cardHolderNameValidateText = mobileAccountHolderNameNumbersCharactersInvalid
        } else if  cardHolderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            cardHolderNameValidate = true
            cardHolderNameValidateText = mobileAccountHolderNameCannotBeEmpty
        } else {
            cardHolderNameValidate = false
            cardHolderNameValidateText = ""
        }
    }
    
    func checkBankName() {
        if bankName.isEmpty {
            bankNameValidate = true
            bankNameValidateText = mobileBankNameCannotBeEmpty
        } else {
            bankNameValidate = false
            bankNameValidateText = ""
        }
    }
    
    func checkBankAccountNumber() {
        if bankCardNumber.isEmpty {
            bankCardNumberValidate = true
            bankCardNumberValidateText = mobileBankAccountNumberCannotbeempty
        } else if bankCardNumber.count < 5 || bankCardNumber.count > 40 {
            bankCardNumberValidate = true
            bankCardNumberValidateText = mobileBankCardNumberMustBeRangeDigits
        } else {
            bankCardNumberValidate = false
            bankCardNumberValidateText = ""
        }
    }
    
    func checkAccountOpenAddress() {
        if accountOpenAddress.isEmpty {
            accountOpenAddressValidate = true
            accountOpenAddressValidateText = mobileBankBranchNameCannotbeempty
        } else if accountOpenAddress.isContainNumber() || !accountOpenAddress.checkInput(InputAllow.khmerEnglishChinaCharacters.rawValue) {
            accountOpenAddressValidate = true
            accountOpenAddressValidateText = mobileBankBranchNameNumbersCharactersInvalid
        } else if  accountOpenAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            accountOpenAddressValidate = true
            accountOpenAddressValidateText = mobileBankBranchNameCannotbeempty
        } else {
            accountOpenAddressValidate = false
            accountOpenAddressValidateText = ""
        }
    }
    
    func registerBankAccount(completion: @escaping () -> Void) {
        checkCardHolderName()        
        checkBankName()
        checkBankAccountNumber()
        checkAccountOpenAddress()
        checkPaymentCode()
        
        if !cardHolderNameValidate && !bankNameValidate && !bankCardNumberValidate && !accountOpenAddressValidate && !paymentCodeValidate {
            // I hard code bank type 1 but in they have 3 type: 1.bank 2:virtual coin 3:huione
            CustomLoader.show(autoHide: true)
            let router = BankCardRouter.registerBankAcc(model: .init(
                bankId: bankId,
                bankType: 1,
                bankName: bankName,
                bankAccount: bankCardNumber,
                address: accountOpenAddress.trimmingCharacters(in: .whitespacesAndNewlines),
                realName: cardHolderName.trimmingCharacters(in: .whitespacesAndNewlines),
                paymentCode: paymentCode))
            RestApi.fetchData(urlRequest: router) { (res: ApiResponseDataModel<SuccessSubmitBankCard>) in
                CustomLoader.hide()
                if res.code == 0 {
                    completion()
                } else {
                    Toast.showNegativeMessage(message: res.message)
                }
            } failure: { backendError in
                CustomLoader.hide()
                debugPrint(backendError.errorDescription)
                Toast.showNegativeMessage(message: backendError.errorDescription)
            }
        }
    }
    
    func updateUserCardPaymentCode(id: Int, completion: @escaping () -> Void) {
        checkPaymentCode()
        
        if !paymentCodeValidate {
            CustomLoader.show(autoHide: true)
            RestApi.fetchData(urlRequest: BankCardRouter.updateBankAcc(id: id, paymentCode: self.paymentCode)) { (res: ApiResponseDataModel<String>) in
                CustomLoader.hide()
                if res.code == 0 {
                    completion()
                } else {
                    Toast.showNegativeMessage(message: res.message)
                }
            } failure: { backendError in
                CustomLoader.hide()
                debugPrint(backendError.errorDescription)
                Toast.showNegativeMessage(message: backendError.errorDescription)
            }
        }
    }
    
    func submitUploadScreenshot(imageData: [ImageData]) {
        CustomLoader.show()
        RestApi.performMultiPartFile(params: [:], imageDataArray: imageData, urlRequest: DepositApiRouter.uploadScreenshot) { (res: ApiResponseDataModel<ScreenshotModel>) in
            CustomLoader.hide()
            if let datas = res.datas {
                self.paymentCodeValidate = false
                self.paymentCode = datas.url ?? ""
            } else {
                self.image = UIImage()
                self.fileName = ""
            }
        } failure: { backendError in
            self.image = UIImage()
            self.fileName = ""
            CustomLoader.hide()
            debugPrint("failure", backendError)
            Toast.showNegativeMessage(message: backendError.errorDescription)
        }
    }
    func checkPaymentCode() {
        if paymentCode == "" {
            paymentCodeValidate = true
        } else {
            paymentCodeValidate = false
        }
    }
    
    func clearTextfield() {
        cardHolderName = ""
        bankName = ""
        bankId = 0
        bankCardNumber = ""
        accountOpenAddress = ""
        image = UIImage()
        fileName = ""
        paymentCode = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02, execute: { [self] in
            cardHolderNameValidate = false
            bankNameValidate = false
            bankCardNumberValidate = false
            accountOpenAddressValidate = false
            paymentCodeValidate = false
        })
    }
    
//    func setWithdrawDefaultbank(data: BankCardWithDrawList?) {
//        if let bankList = data {
//            for item in bankList.data ?? [] where item.defaultCard == 1 {
//                let defaultWithdrawBank = BankCardWithDraw(bankID: item.bankID,
//                                                               bankName: item.bankName,
//                                                               bankLogo: item.bankLogo,
//                                                               id: item.id,
//                                                               realName: item.realName,
//                                                               defaultCard: item.defaultCard,
//                                                               bankAccount: item.bankAccount)
//                UserDataManager.shared.defaultWithdrawBank = defaultWithdrawBank
//            }
//        }
//    }
}
