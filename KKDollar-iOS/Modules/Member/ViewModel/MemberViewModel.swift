//
//  MemberViewModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 1/9/23.
//

import Foundation
import SwiftUI

class MemberViewModel: ObservableObject {
    // MARK: VIP
    @Published var levelinfo: LevelInfoModel?
    @Published var showAccumulatedDeposit: Bool = false
    
    @Published var vipDescription: [NSAttributedString] = []
    @Published var userData: UserInfoDataModel?
    @Published var isLoading: Bool = false
    @Published var isFetched: Bool = false
    @Published var userBankList: [UserBankCardModel]?
    @Published var openAddBankcardView: Bool = false
    @Published var isMoneyLoading: Bool = false
    @Published var tgUserBalance: TGCurrencyDatas?
    @Published var isTGMoneyLoading: Bool = false
    @Published var balanceAmount: Double = 0.0
    
    func getUserBankCardWithDrawList(completion: @escaping () -> Void) {
        if UserDataManager.shared.isUserLoggedIn() {
            RestApi.fetchData(urlRequest: BankCardRouter.getUserBankList) { (res: ApiResponseDataModel<[UserBankCardModel]>) in
                if let datas = res.datas {
                    self.userBankList = datas
                    completion()
                } else {
                    self.userBankList = []
                    if res.message.count > 0 {
                        Toast.showNegativeMessage(message: res.message)
                    }
                    completion()
                }
            } failure: { backendError in
                debugPrint(backendError.errorDescription)
                self.userBankList = []
                completion()
            }
        }
    }
    func getUserMoneyData(completion: @escaping (_ data: UserMoneyData?) -> Void) {
        RestApi.fetchData(urlRequest: MemberApiRouter.getUserMoney) { (res: ApiResponseDataModel<UserMoneyData>) in
            if let userMoney = res.datas {
                UserDataManager.shared.setUserMoney(userMoney: userMoney)
                Configuration.userBalance = Double(userMoney.money ?? "") ?? 0.00
                completion(userMoney)
            } else {
                completion(nil)
            }
        } failure: { _ in
            debugPrint("failure")
            completion(nil)
        }
    }
    
    func getTGUserMoney(currency: String) {
        self.isTGMoneyLoading = true
        RestApi.fetchData(urlRequest: MemberApiRouter.getTGUserMoney(currency: currency)) { (res: ApiResponseDataModel<TGCurrencyDatas>) in
            if let userMoney = res.datas {
                self.tgUserBalance = userMoney
            }
            self.isTGMoneyLoading = false
        } failure: { _ in
            debugPrint("failure")
            self.isTGMoneyLoading = false
        }
    }
    
    func requestOneKeyRestore(completion: @escaping (Bool) -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: MemberApiRouter.oneKeyRestore) { (res: ApiResponseDataModel<UserMoneyData>) in
            if res.code == 0 {
                CustomLoader.hide()
                Toast.showPositiveMessage(message: res.message)
                completion(true)
            } else {
                CustomLoader.hide()
                Toast.showNegativeMessage(message: res.message)
                completion(false)
            }
        } failure: { _ in
            debugPrint("failure")
            CustomLoader.hide()
            completion(false)
        }
    }
    
    func getUserData(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: LoginRouter.getUserInfo) { (data: ApiResponseDataModel<UserInfoDataModel>) in
            if let userData = data.datas {
                UserDataManager.shared.saveUserData(loginData: userData)
                self.userData = userData
//                Datamanager.shared.userId = userData.userID ?? 0
//                Datamanager.shared.userName = (userData.account ?? "").count > 0 ? (userData.account ?? "") : (userData.name ?? "")
//                Datamanager.shared.loginUserChips = (userData.chips ?? "1,2,5,10,20,50,100,200,500,1000,2000,5000,10000")
                completion()
            } else {
                completion()
            }
        } failure: { err in
            debugPrint("failure", err)
            self.isLoading = false
            completion()
        }
    }
    
    func getVipLevelInfo(completion: @escaping (_ data: LevelInfoModel?) -> Void) {
        RestApi.fetchData(urlRequest: MemberApiRouter.vipLevelInfo) { (res: ApiResponseDataModel<LevelInfoModel>) in
            if let levelInfo = res.datas {
                self.levelinfo = levelInfo
                if let config = levelInfo.vipConfiguration?.configurations {
                    self.showAccumulatedDeposit = config.first(where: {$0.vipLevel == levelInfo.nextLevel})?.depositsPromotionVisibility == 1
                }
                completion(levelInfo)
            } else {
                completion(nil)
            }
        } failure: { _ in
            debugPrint("failure")
            completion(nil)
        }
    }
    
    func getSingleRecoverWallet(gameVenueCode: String, completion: @escaping (ApiResponseDataModel<String?>?) -> Void) {
        RestApi.fetchData(urlRequest: MemberApiRouter.getSingleRecover(gameVenueCode: gameVenueCode)) { (res: ApiResponseDataModel<String?>) in
            if let walletName = UserPreference.shared.getLastWalletSelectedName() {
                if walletName == gameVenueCode {
                    UserPreference.shared.saveLastWalletSelectedName(name: "")
                }
            }
            completion(res)
        } failure: { _ in
            completion(nil)
            debugPrint("failure")
        }
    }
    
    func requestReceiveAward(type: Int, level: Int, completion: @escaping () -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: MemberApiRouter.receiveAward(awardType: type, level: level)) { (data: ApiResponseDataModel<Bool?>) in
            if data.code == 0 {
                completion()
            } else {
                Toast.showNegativeMessage(message: data.message)
            }
            CustomLoader.hide()
        } failure: { _ in
            debugPrint("failure")
            CustomLoader.hide()
        }
    }
    
    func valueProgressBar(data: LevelInfoModel) -> Double {
        var water = 0.0
        if water < 0 {
            water = 0
        } else if water > 1 || (data.level == 10 && data.nextLevel == 10) {
            water = 1
        } else if Double(data.riseWater) != 0 {
            water = Double(data.currentWater)! / ((Double(data.riseWater) ?? 0) * 1.0)
        }
        if water > 1 {
            water = 1
        }
        return Double(water)
    }
    
    func getLevelInfoWithShowtip(type: Int, data: LevelInfoModel) -> Bool {
        var isShowDot = false
        var ishasRiseFlag = false
        if let levels = levelinfo?.vipConfiguration?.configurations {
            ishasRiseFlag = levels.contains { $0.hasRiseFlag == 2 }
        }

        if data.todayAwardFlag || ishasRiseFlag {// VIP是否可以今日领取/ 晋级领取
            isShowDot = true
        }
        return isShowDot
    }
}
