//
//  ActivityViewModel+Ext.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 25/09/24.
//

import Foundation

// claim Running Water Activity
extension ActivityViewModel {
    func getTournamentRankingList(activityId: Int, amount: Int, pageNum: Int, completion: @escaping (Bool) -> Void) {
        
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId,
            "level": amount,
            "pageNum": pageNum,
            "pageSize": Constants.pageSize
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.getRankingList(dict: dict)) { (data: ApiResponseDataModel<ActivityRankListModel>) in
            if data.code == 0 {
                self.activityRankDetails = data.datas
                if pageNum == 1 {
                    self.activityRankList = data.datas?.data ?? []
                } else {
                    self.activityRankList.append(contentsOf: (data.datas?.data ?? []))
                }
                completion(true)
            } else {
                // Show error message if code != 0
                AlertMessage.shared.showAlertTopOnView(message: data.message)
                completion(false)
            }
        } failure: { err in
            // Handle error messages here
            debugPrint("failure", err)
            completion(false)
        }
    }
    func claimRunningWaterActivity(dict: [String: Any], completion: @escaping (Bool) -> Void) {
        
        RestApi.fetchData(urlRequest: ActivityApiRouter.claimRunningWaterActivity(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
            } else {
                AlertMessage.shared.showAlertTopOnView(message: data.message)
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(false)
        }
    }

    func claimTournamentReward(dict: [String: Any], completion: @escaping (Bool) -> Void) {
        
        RestApi.fetchData(urlRequest: ActivityApiRouter.claimTournamentReward(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
            } else {
                AlertMessage.shared.showAlertTopOnView(message: data.message)
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(false)
        }
    }

    func getRedEnvelopRemainCount(dict: [String: Any], completion: @escaping (Bool) -> Void) {
//        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: ActivityApiRouter.getRedEnvelopRemainCount(dict: dict)) { (data: ApiResponseDataModel<RedPackRemainCountModel>) in
            if data.code == 0 {
                self.getRedEnvelopRemainCounts = data.datas
                completion(true)
//                CustomLoader.hide()
            } else {
                CustomLoader.hide()
//                AlertMessage.shared.showAlertTopOnView(message: data.message)
//                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            CustomLoader.hide()
//            completion(false)
        }
    } 
    
    func claimActivityReward(dict: [String: Any], completion: @escaping (Bool) -> Void) {
        
        RestApi.fetchData(urlRequest: ActivityApiRouter.claimActivityReward(dict: dict)) { (data: ApiResponseDataModel<String>) in
            if data.code == 0 {
                completion(true)
            } else {
                AlertMessage.shared.showAlertTopOnView(message: data.message)
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
            completion(false)
        }
    }
    
    func getPrizeClaimList( completion: @escaping () -> Void) {
//        self.isPrizeClaimLoading = true
        RestApi.fetchData(urlRequest: ActivityApiRouter.getPrizeClaimList) {(res: ApiResponseDataModel<[PrizeClaimData]>) in
            if res.code == 0, let datas = res.datas {
                self.arrPrizeClaim = datas
                completion()
                self.isPrizeClaimLoading = false
            } else {
                self.arrPrizeClaim = []
                completion()
                self.isPrizeClaimLoading = false
                Toast.showNegativeMessage(message: res.message)
            }
        } failure: { err in
            self.arrPrizeClaim = []
            self.isPrizeClaimLoading = false
            debugPrint("failure", err)
            completion()
        }
    } 
    
    func claimActivityAmount(activityId: Int, completion: @escaping (Bool) -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.claimActivityAmount(dict: dict)) {(res: ApiResponseDataModel<String>) in
            if res.code == 0 {
                completion(true)
            } else {
                completion(false)
                self.isPrizeClaimLoading = false
                Toast.showNegativeMessage(message: res.message)
            }
        } failure: { err in
            debugPrint("failure", err)
            self.isPrizeClaimLoading = false
            Toast.showNegativeMessage(message: err.errorDescription)
            completion(false)
        }
    }  
    
    func runningWater(activityId: Int, completion: @escaping () -> Void) {
        var dict: [String: Any] = [:]
        dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: ActivityApiRouter.runningWater(dict: dict)) {(res: ApiResponseDataModel<RunningWaterModel>) in
            if let datas = res.datas {
                self.runningWaterModel = datas
                completion()
            } else {
                completion()
            }
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
    
    func getUserData(completion: @escaping (Bool) -> Void) {
    
        RestApi.fetchData(urlRequest: LoginRouter.getUserInfo) { (data: ApiResponseDataModel<UserInfoDataModel>) in
            if let userData = data.datas {
                UserDataManager.shared.saveUserData(loginData: userData)
                self.memberAcc = UserDataManager.shared.getUserData()?.account ?? ""
                completion(true)
               
            } else {
                completion(false)
                self.isPrizeClaimLoading = false
            }
        } failure: { err in
            debugPrint("failure", err)
           
            Toast.showNegativeMessage(message: err.errorDescription)
            completion(false)
            
        }
    }

    func updateStatusOfAmount(arrDays: [AwardProgramme]) {
        if let currentDayIndex = self.registerActivityCustomerInfo?.dayIndex,
           let daysReceived = self.registerActivityCustomerInfo?.daysReceived {
            
            self.arrAwardProgram = arrDays.map { award in
                var updatedAward = award
                let dayInt = Int(award.day ?? "0") ?? 0
                
                // Determine if it's today
                updatedAward.isToday = (dayInt == currentDayIndex)
                // Determine the status
                if daysReceived.contains(dayInt) {
                    updatedAward.status = .passed
                } else if dayInt < currentDayIndex {
                    updatedAward.status = .missed
                } else if updatedAward.isToday ?? false {
                    if self.leftProgress == 1 || self.rightProgress == 1 {
                                updatedAward.status = .recieved
                                isRecieveEnabled = true
                            } else {
                                updatedAward.status = .inProgress
                                isRecieveEnabled = false
                            }
                } else {
                    updatedAward.status = .lock
                }
                return updatedAward
            }
        }
    }
    
    func showImgBaseOnStatus(awardProgram: AwardProgramme) -> ImageResource {
        switch awardProgram.status {
        case .passed:
            return .recieved
        case .lock:
            return .lockAmount
        case .missed:
            return .missed
        case .inProgress:
            if isActivityStarted {
                return .inProcess
            } else {
                return .lockAmount
            }
        case .recieved:
            return .star
        default:
            return .lockAmount
        }
    }
    
    func getNewMemberFDJoinInfo(activityId: Int) {
        let dict: [String: Any] = [
            "activityId": activityId
        ]
        print(">>>>>activityType", activityType)
        if activityType == 11 {
          
            RestApi.fetchData(urlRequest: ActivityApiRouter.getDailyFDJoinInfo(dict: dict)) { (res: ApiResponseDataModel<NewMemberFDJoinInfoModel>) in
                if res.code == 0 {
                    self.newMemberFDJoinInfoModel = res.datas
                }
            } failure: { _ in
                
            }
        } else if activityType == 12 {
            RestApi.fetchData(urlRequest: ActivityApiRouter.getNewMemberFDJoinInfo(dict: dict)) { (res: ApiResponseDataModel<NewMemberFDJoinInfoModel>) in
                if res.code == 0 {
                    self.newMemberFDJoinInfoModel = res.datas
                }
            } failure: { _ in
                
            }
        }
    }
}
