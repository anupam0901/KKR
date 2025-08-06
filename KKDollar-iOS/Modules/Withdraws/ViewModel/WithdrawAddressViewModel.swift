//
//  AddressViewModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 29/10/24.
//

import Foundation

class WithdrawAddressViewModel: ObservableObject {
    // MARK: Add Address
    @Published var coinCurrencyList: [VirtualCoinlistModel]?
    @Published var protocolList: [CoinProtocolsList]?
    @Published var selectedProtocol: CoinProtocolsList?
    @Published var currencyTf = ""
    @Published var protocolAddressTf = ""
    
    @Published var nameTf: String = ""
    @Published var nameTfValidate: Bool = false
    @Published var nameTfValidateText: String = ""
    
    @Published var addressTf: String = ""
    @Published var addressTfValidate: Bool = false
    @Published var addressTfValidateText: String = ""
    
    @Published var showCurrencyDropDown: Bool = false
    @Published var showProtocolDropDown: Bool = false
    
    func clearTextfield() {
        selectedProtocol = nil
        currencyTf = ""
        protocolAddressTf = ""
        nameTf = ""
        nameTfValidateText = ""
        addressTf = ""
        addressTfValidateText = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02, execute: {
            self.nameTfValidate = false
            self.addressTfValidate = false
        })
    }
    
    func getVirtualCoinlist(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: WithdrawRouter.getVirtualCoinlist) { (res: ApiResponseDataModel<[VirtualCoinlistModel]>) in
            if let datas = res.datas {
                self.coinCurrencyList = datas
            }
            completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }

    func onAddAddressCrypto(completion: @escaping (Bool) -> Void) {
        let dict: [String: Any] = [
            "virtualCoinId": selectedProtocol?.virtualCoinID ?? 0,
            "protocolsId": selectedProtocol?.id ?? 0,
            "virtualCoinAddress": addressTf,
            "holderName": nameTf
        ]
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: WithdrawRouter.addAddress(dict: dict)) { (res: ApiResponseDataModel<String?>) in
            if res.code == 0 {
                completion(true)
            } else {
                Toast.showNegativeMessage(message: res.message)
                completion(false)
            }
            CustomLoader.hide()
        } failure: { err in
            debugPrint("failure", err)
            CustomLoader.hide()
            completion(false)
        }
    }
    
    func checkName() {
        if nameTf.isEmpty {
            nameTfValidate = true
            nameTfValidateText = mobileNameCannotBeEmpty
        } else if nameTf.isContainNumber() || !nameTf.checkInput(InputAllow.khmerEnglishChinaCharacters.rawValue) {
            nameTfValidate = true
            nameTfValidateText = mobileNameNumbersCharactersInvalid
        } else {
            nameTfValidate = false
            nameTfValidateText = ""
        }
    }
    
    func checkAccountOpenAddress() {
        if addressTf.isEmpty {
            addressTfValidate = true
            addressTfValidateText = mobileAddressCannotBeEmpty
        } else if !addressTf.checkSpaceAndSpecialChars() {
            addressTfValidate = true
            addressTfValidateText = mobileAddressCannotContainInvalidCharacters
        } else {
            addressTfValidate = false
            addressTfValidateText = ""
        }
    }
    
    func disableButtonAddAddress() -> Bool {
        if currencyTf.isEmpty || protocolAddressTf.isEmpty || nameTf.isEmpty || nameTfValidate || addressTf.isEmpty || addressTfValidate {
            return true
        } else {
            return false
        }
    }
    
}
