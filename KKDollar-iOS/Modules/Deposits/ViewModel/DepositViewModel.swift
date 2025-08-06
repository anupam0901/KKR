//
//  DepositViewModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 28/8/23.
//

import Foundation
import SwiftUI

class DepositViewModel: ObservableObject {
    @Published var indexTabBar = 0
    @Published var isLoadingOnline: Bool = false
    @Published var isLoadingOffline: Bool = false
    @Published var isLoadingCrypto: Bool = false
    @Published var isLoadingHistory: Bool = false
    @Published var showActivityLimitPopup: Bool = false

    // MARK: For Online recharge
    @Published var paySwitchPageList: [DepositePaySwitchPageModel]?
    @Published var selectedPaySwitch: DepositePaySwitchPageModel?
    
    // MARK: For Offline recharge
    @Published var collectBankCardList: [CollectBankCardModel]?
    @Published var selectedBankCard: CollectBankCardModel?
    @Published var bankcardListModel: BankcardList?
    @Published var selectedBankCardIndex: Int = 0
    @Published var bankcardDetailTabIndex: Int = 0
    
    @Published var depositHistoryList: [DepositHistory] = []
    @Published var depositHistoryCount: Int = 0
    
    @Published var isChargeSwitch: Bool = true
    @Published var isOnlineLinkGenerated: Bool = false
    @Published var onlineRechargePaymentLink: String = ""
    @Published var selectedTabIndex = 0
    @Published var currentPage = 0
    @Published var queryStatusIndex = 0
    @Published var startTime: String = ""
    @Published var endTime: String = ""
    
    @Published var voucherLink: String = ""
    
    // MARK: Static Value
    @Published var selectAmounts = [mobileCustomize.localizable, "100", "300", "500", "1000", "5000", "10000", "30000", "50000"]
    @Published var selectedAmountIndex: Int = 0
    
    @Published var minRechargeAmount: Int = 1
    @Published var maxRechargeAmount: Int = 50000
    // MARK: TextField
    @Published var depositAmountPlaceHolder: String = ""
    @Published var cryptoDepositAmountPlaceHolder: String = ""
    @Published var offlineDepositAmountPlaceHolder: String = ""
    @Published var depositAmount: String = ""
    @Published var depositAmountValidate: Bool = false
    @Published var cryptoDepositAmountValidate: Bool = false
    @Published var offlineDepositAmountValidate: Bool = false
    @Published var depositAmountValidateText: String = ""
    @Published var cryptoDepositAmountValidateText: String = ""
    @Published var offlineDepositAmountValidateText: String = ""
    
    @Published var remmitterName = ""
    @Published var refferenceId = ""
    @Published var currency = ""
    @Published var protocolAddress = ""
    @Published var walletAddress = ""
    @Published var walletId = ""
    @Published var image = UIImage()
    @Published var fileName = ""
    
    // MARK: Crypto
    @Published var showCurrencyDropDown: Bool = false
    @Published var showProtocolDropDown: Bool = false
    @Published var coinCurrencyList: [CoinCurrencyModel]?
    @Published var protocolList: [ProtocolAddressModel]?
    @Published var protocolModel: ProtocolAddressModel?
    
    func clearTextFieldData() {
        selectedAmountIndex = 0
        depositAmount = ""
        cryptoDepositAmountPlaceHolder = mobileDepositAmount.localizable
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: {
            self.depositAmountValidate = false
            self.offlineDepositAmountValidate = false
            self.depositAmountValidateText = ""
            self.offlineDepositAmountValidateText = ""
        })
        remmitterName = ""
        voucherLink = ""
        refferenceId = ""
        fileName = ""
        currency = ""
        protocolList = []
        protocolAddress = ""
        walletAddress = ""
        walletId = ""
        image = UIImage()
    }
    
    func onSubmit(apiCall: @escaping () -> Void) {
        if let activity = Configuration.selectRechargeActivityRange {
            let amount = Double(depositAmount) ?? 0
            let min = activity.minAmount
            let max = activity.maxAmount
            if amount < min || amount > max {
                AlertMessage.shared.showAlertWithButton(title: mobileAlert.localizable, message: mobileAmountExceedsSpecifiedRange.localizable) { btn in
                    if btn == 1 {
                        apiCall()
                    }
                }
            } else {
                apiCall()
            }
        } else if let popupLimit = Configuration.dailyRechargeActivityAmountModel {
            let amount = Double(depositAmount) ?? 0
            let min = popupLimit.minAmount
            if amount < min {
                showActivityLimitPopup = true
            } else {
                apiCall()
            }
        } else {
            apiCall()
        }
    }
}

// MARK: Online Deposit
extension DepositViewModel {
    func getFindPaySwitchPage(completion: @escaping ([DepositePaySwitchPageModel]?) -> Void) {
        RestApi.fetchData(urlRequest: DepositApiRouter.getFindPaySwitchPage) { (res: ApiResponseDataModel<[DepositePaySwitchPageModel]>) in
            if let datas = res.datas, !datas.isEmpty {
                self.paySwitchPageList = datas
                self.selectedPaySwitch = datas[0]
                self.depositAmountPlaceHolder = self.showPlaceHolderOnlineAmount()
                completion(datas)
            } else {
                completion([])
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
            completion([])
        }
    }
    
    func submitOnlineToGetPaymentLink(totalAmount: Double, providerId: Int) {
        CustomLoader.show()
        var dict: [String: Any] = [
            "totalAmount": totalAmount,
            "providerId": providerId
        ]
        if let activityId = Configuration.selectRechargeActivityRange?.id {
            dict["activityId"] = activityId
        }
        if let activityId = Configuration.dailyRechargeActivityAmountModel?.id {
            dict["activityId"] = activityId
        }
        RestApi.fetchData(urlRequest: DepositApiRouter.generatePaymentLink(dict: dict)) {(data: ApiResponseDataModel<String?>) in
            CustomLoader.hide()
            if let link = data.datas {
                self.clearTextFieldData()
              
                self.onlineRechargePaymentLink = link ?? ""
//                self.isOnlineLinkGenerated = true
                if let url = URL(string: link ?? "") {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            } else {
                CustomLoader.hide()
                Toast.showNegativeMessage(message: data.message)
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
            CustomLoader.hide()
        }
    }
    
    private func filterAmounts(maxAmount: Int) {
        let staticAmount = [mobileCustomize.localizable, "100", "300", "500", "1000", "5000", "10000", "30000", "50000"]
        selectAmounts = staticAmount.filter { Int($0) ?? 0 <= maxAmount }
    }
    func setDefaultAmount() {
        minRechargeAmount = 1
        maxRechargeAmount = 50000
        self.filterAmounts(maxAmount: maxRechargeAmount)
    }
    func showPlaceHolderOnlineAmount() -> String {
        if let activity = Configuration.selectRechargeActivityRange {
            minRechargeAmount = Int(activity.minAmount)
            maxRechargeAmount = Int(activity.maxAmount)
            self.filterAmounts(maxAmount: maxRechargeAmount)
            return "\(mobileDepositAmount.localizable) (\(mobileMin.localizable) \(minRechargeAmount) - \(mobileMax.localizable) \(maxRechargeAmount))"
        } else {
            if let min = selectedPaySwitch?.singleMinReceive, let max = selectedPaySwitch?.singleMaxReceive {
                minRechargeAmount = Int(min)
                maxRechargeAmount = Int(max)
                self.filterAmounts(maxAmount: maxRechargeAmount)
                return "\(mobileDepositAmount.localizable) (\(mobileMin.localizable) \(minRechargeAmount) - \(mobileMax.localizable) \(maxRechargeAmount))"
            } else {
                self.setDefaultAmount()
                return mobileDepositAmount.localizable
            }
        }
    }
    
    func showPlaceHolderCryptoAmount() -> String {
        if let activity = Configuration.selectRechargeActivityRange {
            minRechargeAmount = Int(activity.minAmount)
            maxRechargeAmount = Int(activity.maxAmount)
            self.filterAmounts(maxAmount: maxRechargeAmount)
            return "\(mobileDepositAmount.localizable) (\(mobileMin.localizable) \(minRechargeAmount) - \(mobileMax.localizable) \(maxRechargeAmount))"
        } else {
            if let min = protocolModel?.singleMinReceive, let max = protocolModel?.singleMaxReceive {
                minRechargeAmount = Int(min)
                maxRechargeAmount = Int(max)
                self.filterAmounts(maxAmount: maxRechargeAmount)
                return "\(mobileDepositAmount.localizable) (\(mobileMin.localizable) \(minRechargeAmount) - \(mobileMax.localizable) \(maxRechargeAmount))"
            } else {
                self.setDefaultAmount()
                return mobileDepositAmount.localizable
            }
        }
    }
    
    func showPlaceHolderOfflineAmount() -> String {
        if let activity = Configuration.selectRechargeActivityRange {
            minRechargeAmount = Int(activity.minAmount)
            maxRechargeAmount = Int(activity.maxAmount)
            self.filterAmounts(maxAmount: maxRechargeAmount)
            return "\(mobileDepositAmount.localizable) (\(mobileMin.localizable) \(minRechargeAmount) - \(mobileMax.localizable) \(maxRechargeAmount))"
        } else {
            if let min = bankcardListModel?.singleMinReceive, let max = bankcardListModel?.singleMaxReceive {
                minRechargeAmount = Int(min)
                maxRechargeAmount = Int(max)
                self.filterAmounts(maxAmount: maxRechargeAmount)
                return "\(mobileDepositAmount.localizable) (\(mobileMin.localizable) \(minRechargeAmount) - \(mobileMax.localizable) \(maxRechargeAmount))"
            } else {
                self.setDefaultAmount()
                return mobileDepositAmount.localizable
            }
        }
    }
    
    func isDisableOnlineDepositButton() -> Bool {
        if depositAmount.isEmpty || Int(depositAmount) ?? 0 <= 0 || depositAmountValidate {
            return true
        } else {
            return false
        }
    }
    
    func checkAmountOnlineDeposit() {
        let amount = Double(depositAmount) ?? 0
        let min = selectedPaySwitch?.singleMinReceive ?? 0
        let max = selectedPaySwitch?.singleMaxReceive ?? 0
        if min == 0 && max == 0 || amount <= 0 {
            depositAmountValidate = true
            depositAmountValidateText = mobileInvalidDepositAmount
         } else if amount < min || amount > max || amount <= 0 {
             depositAmountValidate = true
             depositAmountValidateText = mobileInvalidDepositAmount
         } else if depositAmount.isEmpty {
             depositAmountValidate = true
             depositAmountValidateText = mobileDepositAmountRequired.localizable
         } else {
            depositAmountValidate = false
            depositAmountValidateText = ""
        }
        
        if amount > 0 && indexTabBar == 0 && floor(amount) != amount {
            depositAmount = "\(Int(amount))"
        }
    }
    
    func checkAmountCryptoDeposit() {
        let amount = Double(depositAmount) ?? 0
        let min = protocolModel?.singleMinReceive ?? 0
        let max = protocolModel?.singleMaxReceive ?? 0
       if min == 0 && max == 0 || amount <= 0 {
           cryptoDepositAmountValidate = true
           cryptoDepositAmountValidateText = mobileInvalidDepositAmount
        } else if amount < min || amount > max || amount <= 0 {
            cryptoDepositAmountValidate = true
            cryptoDepositAmountValidateText = mobileInvalidDepositAmount
        } else if depositAmount.isEmpty {
            cryptoDepositAmountValidate = true
            cryptoDepositAmountValidateText = mobileDepositAmountRequired.localizable
        } else {
            cryptoDepositAmountValidate = false
            cryptoDepositAmountValidateText = ""
        }
    } 
    func checkAmounOfflineDeposit() {
        let amount = Double(depositAmount) ?? 0
        let min = bankcardListModel?.singleMinReceive ?? 0
        let max = bankcardListModel?.singleMaxReceive ?? 0
        if depositAmount.isEmpty {
            offlineDepositAmountValidate = true
            offlineDepositAmountValidateText = mobileDepositAmountRequired.localizable
        } else if min == 0 && max == 0 || amount <= 0 {
            offlineDepositAmountValidate = true
            offlineDepositAmountValidateText = mobileInvalidDepositAmount
        } else if amount < min || amount > max || amount <= 0 {
            offlineDepositAmountValidate = true
            offlineDepositAmountValidateText = mobileInvalidDepositAmount
        } else {
            offlineDepositAmountValidate = false
            offlineDepositAmountValidateText = ""
        }
    }
}

// MARK: Offline Deposit
extension DepositViewModel {
    func getCollectBankCardList(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: DepositApiRouter.collectBankCard) { (res: ApiResponseDataModel<[CollectBankCardModel]>) in
            if let datas = res.datas, !datas.isEmpty {
                self.collectBankCardList = datas
                self.selectedBankCard = datas[0]
                self.bankcardListModel = datas[0].bankcardList?[0]
                self.offlineDepositAmountPlaceHolder = self.showPlaceHolderOfflineAmount()
                completion()
            } else {
                completion()
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
            completion()
        }
    }
    
    func offlineRechargeSubmit(requestPay: RequestPayModel, completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict["bankcardId"] = requestPay.bankcardId
        dict["chargeAmount"] = requestPay.chargeAmount
        dict["remitterName"] = requestPay.remitterName
        dict["voucherTransactionID"] = requestPay.isVoucherIdSwitch ? requestPay.voucherTransactionID : ""
        dict["voucher"] = requestPay.isVoucherSwitch ? requestPay.voucher :  ""
        if let activityId = Configuration.selectRechargeActivityRange?.id {
            dict["activityId"] = activityId
        }
        if let activityId = Configuration.dailyRechargeActivityAmountModel?.id {
            dict["activityId"] = activityId
        }
     
        RestApi.fetchData(urlRequest: DepositApiRouter.chargeSubmit(dict: dict)) { (data: ApiResponseDataModel<String?>) in
            if data.code == 0 {
                Toast.showPositiveMessage(message: data.message)
                completion(true)
            } else {
                debugPrint("Error: \(data)")
                Toast.showNegativeMessage(message: data.message)
                completion(false)
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            Toast.showNegativeMessage(message: err.errorDescription)
            debugPrint("failure", err)
            completion(false)
        }
    }
    
    func submitUploadScreenshot(imageData: [ImageData]) {
        CustomLoader.show()
        RestApi.performMultiPartFile(params: [:], imageDataArray: imageData, urlRequest: DepositApiRouter.uploadScreenshot) { (res: ApiResponseDataModel<ScreenshotModel>) in
            CustomLoader.hide()
            if let datas = res.datas {
                self.voucherLink = datas.url ?? ""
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
}

// MARK: Crypto Deposit
extension DepositViewModel {
    func getCoinCurrency(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: DepositApiRouter.getCoinCurrencyList) { (res: ApiResponseDataModel<[CoinCurrencyModel]>) in
            if let datas = res.datas {
                self.coinCurrencyList = datas
                self.cryptoDepositAmountPlaceHolder = mobileDepositAmount.localizable
            }
            completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
    
    func onSubmitCryptoDeposit(requestPay: RequestPayModel, completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict["merchantId"] = UserDataManager.shared.merchantId
        dict["remitterName"] = requestPay.remitterName
        dict["chargeAmount"] = requestPay.chargeAmount
        dict["walletAddress"] = requestPay.walletAddress
        dict["walletAddressID"] = requestPay.walletAddressID
        dict["voucherTransactionID"] = requestPay.isVoucherIdSwitch ? requestPay.voucherTransactionID : ""
        dict["voucher"] = requestPay.isVoucherSwitch ? requestPay.voucher : ""
        if let activityId = Configuration.selectRechargeActivityRange?.id {
            dict["activityId"] = activityId
        }
        if let activityId = Configuration.dailyRechargeActivityAmountModel?.id {
            dict["activityId"] = activityId
        }
        RestApi.fetchData(urlRequest: DepositApiRouter.submitCryptoDeposit(dict: dict)) { (res: ApiResponseDataModel<String?>) in
            if res.code == 0 {
                Toast.showPositiveMessage(message: res.message)
                completion(true)
            } else {
                debugPrint("Erorr:\(res)")
                Toast.showNegativeMessage(message: res.message)
                completion(false)
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
            completion(false)
        }
    }
    
    func enableSubmitBtnOfflineRecharge() -> Bool {
        var isValid = true
        if Int(depositAmount) ?? 0 < 0 || depositAmount.isEmpty {
            isValid = false
        } else if remmitterName.isEmpty {
            isValid = false
        } else if voucherLink.isEmpty && Configuration.authSettings?.rechargedVoucherSwitch ?? false {
            isValid = false
        } else if refferenceId.isEmpty && Configuration.authSettings?.rechargedVoucherIdSwitch ?? false {
            isValid = false
        }
        
        if !isValid {
            return false
        }
        return true
    }
    
    func enableSubmitBtnCryptoRecharge() -> Bool {
        var isValid = true
        if Int(depositAmount) ?? 0 < 0 || depositAmount.isEmpty {
            isValid = false
        } else if remmitterName.isEmpty {
            isValid = false
        } else if voucherLink.isEmpty && Configuration.authSettings?.rechargedVoucherSwitch ?? false {
            isValid = false
        } else if refferenceId.isEmpty && Configuration.authSettings?.rechargedVoucherIdSwitch ?? false {
            isValid = false
        } else if walletAddress.isEmpty {
            isValid = false
        } else if cryptoDepositAmountValidate {
            isValid = false
        }
        if !isValid {
            return false
        }
        return true
    }
}

// MARK: Deposit History
extension DepositViewModel {
    func getDepositHistory(pageNum: Int, completion: @escaping () -> Void) {
        let dict: [String: Any] = [
            "orderStatus": queryStatusIndex,
            "startTime": startTime,
            "endTime": endTime,
            "pageNum": pageNum,
            "pageSize": Constants.pageSize
        ]
        RestApi.fetchData(
            urlRequest: DepositApiRouter.getDepositHistory(dict: dict)
        ) {(res: ApiResponseDataModel<DataListing<[DepositHistory]>>) in
            if let model = res.datas {
                self.depositHistoryCount = model.count ?? 0
                if let data = model.data {
                    self.depositHistoryList.append(contentsOf: data)
                }
                completion()
            } else {
                self.depositHistoryList = []
                completion()
            }
        } failure: { err in
            self.depositHistoryList = []
            debugPrint("failure", err)
            completion()
        }
    }
    
    func formattedDateString(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return dateFormatter.string(from: date)
    }

    func startOfDay(for date: Date) -> Date {
        return Calendar.current.startOfDay(for: date)
    }

    func endOfDay(for date: Date) -> Date {
        let calendar = Calendar.current
        return calendar.date(bySettingHour: 23, minute: 59, second: 59, of: date)!
    }

    func getDates(index: Int) {
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // Monday as the first day of the week
        
        let now = Date()
        
        // 1. Today
        if index == 0 {
            startTime = ""
            endTime = ""
        } else if index == 1 {
                    let todayStart = startOfDay(for: now)
                    let todayEnd = endOfDay(for: now)
                    let todayStartString = formattedDateString(from: todayStart)
                    let todayEndString = formattedDateString(from: todayEnd)
            startTime = todayStartString
            endTime = todayEndString
        } else if index == 2 {
            // 2. Yesterday
            let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!
            let yesterdayStart = startOfDay(for: yesterday)
            let yesterdayEnd = endOfDay(for: yesterday)
            let yesterdayStartString = formattedDateString(from: yesterdayStart)
            let yesterdayEndString = formattedDateString(from: yesterdayEnd)
            startTime = yesterdayStartString
            endTime = yesterdayEndString
        } else if index == 3 {
            // 3. Previous three days excluding today
            let todayStart = calendar.startOfDay(for: now)
            let previousThreeDaysEnd = calendar.date(byAdding: .day, value: -1, to: todayStart)!
            let previousThreeDaysStart = calendar.date(byAdding: .day, value: -2, to: previousThreeDaysEnd)!
            let previousThreeDaysStartString = formattedDateString(from: startOfDay(for: previousThreeDaysStart))
            let previousThreeDaysEndString = formattedDateString(from: endOfDay(for: previousThreeDaysEnd))
            startTime = previousThreeDaysStartString
            endTime = previousThreeDaysEndString
        } else if index == 4 ||  index == 5 {
            // 4. This Week (start and end date from Monday to Sunday)
            let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            if index == 4 {
            let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart)!
            let weekStartString = formattedDateString(from: startOfDay(for: weekStart))
            let weekEndString = formattedDateString(from: endOfDay(for: weekEnd))
                startTime = weekStartString
                endTime = weekEndString
            }
            // 5. Last Week (start and end date from Monday to Sunday)
            if index == 5 {
                let lastWeekStart = calendar.date(byAdding: .day, value: -7, to: weekStart)!
                let lastWeekEnd = calendar.date(byAdding: .day, value: -1, to: weekStart)!
                let lastWeekStartString = formattedDateString(from: startOfDay(for: lastWeekStart))
                let lastWeekEndString = formattedDateString(from: endOfDay(for: lastWeekEnd))
                startTime = lastWeekStartString
                endTime = lastWeekEndString
            }
        } else if index == 6 ||  index == 7 {
            // 6. This Month (start and end date)
            let currentMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            if index == 6 {
                let currentMonthEnd = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: currentMonthStart)!
                let currentMonthStartString = formattedDateString(from: startOfDay(for: currentMonthStart))
                let currentMonthEndString = formattedDateString(from: endOfDay(for: currentMonthEnd))
                startTime = currentMonthStartString
                endTime = currentMonthEndString
            }
            
            if index == 7 {
                // 7. Last Month (start and end date)
                let lastMonthEnd = calendar.date(byAdding: .day, value: -1, to: currentMonthStart)!
                let lastMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: lastMonthEnd))!
                let lastMonthStartString = formattedDateString(from: startOfDay(for: lastMonthStart))
                let lastMonthEndString = formattedDateString(from: endOfDay(for: lastMonthEnd))
                startTime = lastMonthStartString
                endTime = lastMonthEndString
            }
        }
    }
}
