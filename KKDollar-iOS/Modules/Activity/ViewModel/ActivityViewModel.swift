//
//  ActivityViewModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 13/09/24.
//

import Foundation
enum TimeStatus {
    case ended
    case started
    case notYet
}

class ActivityViewModel: ObservableObject {
   
    @Published var activityDetails: ActivityDetailsModel?
    @Published var referralInviteBoardModel: ReferralInviteBoardModel?
    @Published var registerActivityCustomerInfo: RegisterBonusActivityCustomerInfoModel?
    @Published var redPackRainLotteryResultdata: RedPackRainLotteryResultModel?
    @Published var redPackRainClickData: RedPackRainClickModel?
    @Published var redEnvelopData: RedPackRain?
    @Published var runningWaterModel: RunningWaterModel?
    @Published var arrPrizeClaim: [PrizeClaimData] = []
    @Published var arrPrizeClaimDetails: [PrizeClaimDetails] = []
    @Published var arrAwardProgram: [AwardProgramme] = []
    @Published var arrRedEnvelop: [RedPackRainTimes] = []
    @Published var totalAmountOfDays: Int = 0
    @Published var activityType: Int = 0
    @Published var leftProgress: CGFloat = 0.0
    @Published var rightProgress: CGFloat = 0.0
    @Published var description: [NSAttributedString] = []
    @Published var qrLink: String = ""
    @Published var isRegisterActivityLoading: Bool = false
    @Published var activityJoinInfo: ActivityJoinInfoModel?
    @Published var isActivityDetailsLoading: Bool = false
    @Published var isReferralActivityLoading: Bool = false
    @Published var isLoadingTournamentRankingList: Bool = false
    @Published var isNotWinRedEnvelop: Bool = false
    @Published var activityRankDetails: ActivityRankListModel?
    @Published var activityRankList: [ActivityList] = []
    @Published var isPrizeClaimLoading: Bool = false
    @Published var isStartedActivity: Bool = false
    @Published var isRecieveEnabled: Bool = false
    @Published var isActivityStarted: Bool = true
    @Published var isActivityCompleted: Bool = false
    @Published var timeLine: String = ""
    @Published var memberAcc: String = ""
    @Published var failMsg: String = ""
//    @Published var envelopClickCount: Int = 0
    @Published var isMoneyLoading: Bool = false
    @Published var userData: UserInfoDataModel?
    @Published var getRedEnvelopRemainCounts: RedPackRemainCountModel?
    @Published var rechargeJoinInfo: RechargeJoinInfoModel?
    @Published var newMemberFDJoinInfoModel: NewMemberFDJoinInfoModel?
    
    func getCustomerBaseInfo(activityId: Int, completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.getCustomerBaseInfo(dict: dict)) { (data: ApiResponseDataModel<RegisterBonusActivityCustomerInfoModel>) in
            if data.code == 0 {
                if let response = data.datas {
                    self.registerActivityCustomerInfo = response
                    completion(true)
                }
                
            } else {
                AlertMessage.shared.showAlert(message: data.message)
                completion(false)
            }
        } failure: { err in
            completion(false)
            debugPrint("failure", err)
        }
    }
    
    func getRegisterRewardReceive(activityId: Int) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        self.isRegisterActivityLoading = true
        RestApi.fetchData(urlRequest: ActivityApiRouter.getRegisterRewardReceive(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                self.getCustomerBaseInfo(activityId: activityId) { _ in
                    self.getActivityDetails(activityId: activityId) { self.isRegisterActivityLoading = false }
                }
            } else {
                self.isRegisterActivityLoading = false
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            self.isRegisterActivityLoading = false
            debugPrint("failure", err)
        }
    }
    
    func getRegchargeRewardReceive(activityId: Int) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        self.isRegisterActivityLoading = true
        RestApi.fetchData(urlRequest: ActivityApiRouter.getRegchargeRewardReceive(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                self.getCustomerBaseInfo(activityId: activityId) { _ in
                    self.getActivityDetails(activityId: activityId) { self.isRegisterActivityLoading = false }
                }
            } else {
                self.isRegisterActivityLoading = false
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            self.isRegisterActivityLoading = false
            debugPrint("failure", err)
        }
    }
    
    func claimReferralBonus(activityId: Int) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.claimReferralAmount(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                Toast.showPositiveMessage(message: "Claimed Successfully")
                self.getInviteBoardDetails(activityId: activityId) {
                    
                }
            } else {
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func getQrLink(activityId: Int, completion: @escaping () -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.getQrLink(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                if let link = data.datas {
                    self.qrLink = link
                }
                completion()
            } else {
                completion()
                AlertMessage.shared.showAlert(message: data.message)
                
            }
        } failure: { err in
            completion()
            debugPrint("failure", err)
        }
    }
    
    func redPackRainLottery(activityId: Int, timeline: String, completion: @escaping () -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId,
            "timeLine": timeline
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.redPackRainLottery(dict: dict)) { (data: ApiResponseDataModel<RedPackRainClickModel>) in
            if data.code == 0 {
                if let datas = data.datas {
                    self.redPackRainClickData = datas
                }
                completion()
            } else {
                completion()
                AlertMessage.shared.showAlert(message: data.message)
                
            }
        } failure: { err in
            completion()
            debugPrint("failure", err)
        }
    }
    
    func redPackRainLotteryResult(activityId: Int, timeline: String, completion: @escaping () -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId,
            "timeLine": timeline
        ]
//        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: ActivityApiRouter.redPackRainLotteryResult(dict: dict)) { (data: ApiResponseDataModel<RedPackRainLotteryResultModel>) in
            if data.code == 0 {
                if let response = data.datas {
                    self.redPackRainLotteryResultdata = response
                }
                completion()
            } else {
                completion()
                AlertMessage.shared.showAlert(message: data.message)
                
            }
        } failure: { err in
            completion()
            debugPrint("failure", err)
        }
    }
    
    func getInviteBoardDetails(activityId: Int, completion: @escaping () -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.getInviteBoardDetails(dict: dict)) { (data: ApiResponseDataModel<ReferralInviteBoardModel>) in
            if data.code == 0 {
                if let data = data.datas {
                    self.referralInviteBoardModel = data
                    completion()
                }
            } else {
                completion()
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            completion()
            debugPrint("failure", err)
        }
    }
    
    func getActivityJoinInfo(activityId: Int, completion: @escaping () -> Void) {
        
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.getJoinActivityInfo(dict: dict)) { (data: ApiResponseDataModel<ActivityJoinInfoModel>) in
            if data.code == 0 {
                self.activityJoinInfo = data.datas
                completion()
            } else {
                // Show error message if code != 0
                AlertMessage.shared.showAlert(message: data.message)
                completion()
            }
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
    
    func getActivityDetails(activityId: Int, completion: @escaping () -> Void) {
        let dict: [String: Any] = ["activityId": activityId]
        self.isActivityDetailsLoading = true

        RestApi.fetchData(urlRequest: ActivityApiRouter.getActivity(dict: dict)) { (data: ApiResponseDataModel<ActivityDetailsModel>) in
            if data.code == 0, let response = data.datas {
//                DispatchQueue.global().async {
                    self.activityDetails = response
                if response.activityStatus == -1 {
                    self.isActivityStarted = false
                } else if response.activityStatus == 1 {
                    self.isActivityCompleted = true
                }
                    if let enevelopData = response.redPackRain {
//                        self.envelopClickCount = 0
                        self.redEnvelopData = enevelopData
                        self.arrRedEnvelop = enevelopData.redPackRainTimes ?? []
                        self.timeLine = self.getFirstTimeWithStatusZero(from: self.arrRedEnvelop) ?? ""
//                        self.rainStartingDelay = enevelopData.delayTime ?? 0
                    }
                    
                    // Handle description conversion
                    var temp: [NSAttributedString] = []
                    if let item = self.activityDetails {
                        temp.append(item.activeDetail?.htmlToAttributedString(isDarkMode: UserPreference.shared.getIsDarkMode()) ?? NSAttributedString(string: ""))
                        DispatchQueue.main.async {
                            self.description = temp
                        }
                    }
                    
                    if let arr = self.activityDetails?.rechargeAndRegisterRule?.awardProgramme {
                        if self.isActivityStarted {
                            let registerBonusActivity = self.activityDetails?.rechargeAndRegisterRule
                            let cumulativeEffectiveFlow = self.registerActivityCustomerInfo?.cumulativeEffectiveFlow ?? 0
                            let maxSingleRecharge = self.registerActivityCustomerInfo?.maxSingleRecharge ?? 0
                            
                            let daySumRechargeAmount = registerBonusActivity?.getAwardDaySumRechargeAmount ?? 1
                            let singleRechargeAmount = registerBonusActivity?.getAwardSingleRechargeAmount ?? 1
                            
                            let leftProgressValue = min(CGFloat(cumulativeEffectiveFlow) / CGFloat(daySumRechargeAmount), 1.0)
                            let rightProgressValue = min(CGFloat(maxSingleRecharge) / CGFloat(singleRechargeAmount), 1.0)
                                if self.leftProgress != leftProgressValue {
                                    self.leftProgress = leftProgressValue
                                }
                                if self.rightProgress != rightProgressValue {
                                    self.rightProgress = rightProgressValue
                                }
                            }
                            self.arrAwardProgram = arr
                            self.totalAmountOfDays = self.arrAwardProgram.map({ $0.amount ?? 0 }).reduce(0, +)
                                self.updateStatusOfAmount(arrDays: arr)

                            self.isActivityDetailsLoading = false
                            completion()
                      
                    } else {
                        DispatchQueue.main.async {
                            self.isActivityDetailsLoading = false
                            completion()
                        }
                    }
//                }
            } else {
                DispatchQueue.main.async {
                    AlertMessage.shared.showAlert(message: data.message)
                    self.isActivityDetailsLoading = false
                    completion()
                }
            }
        } failure: { err in
            DispatchQueue.main.async {
                debugPrint("failure", err)
                self.isActivityDetailsLoading = false
                completion()
            }
        }
    }

    func getFirstTimeWithStatusZero(from data: [RedPackRainTimes]) -> String? {
        return data.compactMap { dayInfo in
                       dayInfo.times?.first { $0.status == 0 }?.timeStr
                   }
                   .first
           }
    
    func joinActivity(dict: [String: Any], completion: @escaping (Bool) -> Void) {
        
        RestApi.fetchData(urlRequest: ActivityApiRouter.joinActivity(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
            } else {
                // Show error message if code != 0
                self.failMsg = data.message
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(false)
        }
        
    }
    
    func returnTimeStatus(_ status: Int) -> String {
        switch status {
        case -1:
            return mobileNotYet
        case 0:
            return mobileStarted
        case 1:
            return mobilOver
        default:
            return ""
        }
    }
    
    func getUserMoneyData(completion: @escaping (_ data: UserMoneyData?) -> Void) {
        self.isMoneyLoading = true
        RestApi.fetchData(urlRequest: MemberApiRouter.getUserMoney) { (res: ApiResponseDataModel<UserMoneyData>) in
            if let userMoney = res.datas {
              
                UserDataManager.shared.setUserMoney(userMoney: userMoney)
                Configuration.userBalance = Double(userMoney.money ?? "") ?? 0.00
                self.isMoneyLoading = false
                completion(userMoney)
            } else {
                self.isMoneyLoading = false
                completion(nil)
              
            }
        } failure: { _ in
            debugPrint("failure")
            self.isMoneyLoading = false
            completion(nil)
        }
    }
    
    func getRechargeJoinInfo(activityId: Int) {
        let dict: [String: Any] = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.getRechargeJoinInfo(dict: dict)) { (res: ApiResponseDataModel<RechargeJoinInfoModel>) in
            if res.code == 0 {
                self.rechargeJoinInfo = res.datas
            }
        } failure: { _ in
            
        }
    }
}
