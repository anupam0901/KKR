//
//  AgentCenterViewModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 15/09/23.
//

import UIKit
import CoreImage.CIFilterBuiltins
import SwiftUI

enum AgentShortType: String {
    case turnover
    case directContribution
    case totalContribution
}
class AgentCenterViewModel: ObservableObject {
    @Published var searchValue: String = ""
    @Published var isLoading: Bool = false
    @Published var moneyDataModel: AgentMoneyDataModel?
    @Published var commissionDataModel: AgentCommissionDataModel?
    @Published var agentCenterModel: AgentCenterModel?
    @Published var qrCodeImage: UIImage?
    @Published var promoCodeLink: String = ""
    @Published var introductionData: AgentIntroductionDataModel?
    @Published var reportData: AgentReportDataModel?
    @Published var inviteCodeModel: InviteCodeModel?
    //    @Published var withdrawalHistoryRecords: [WithdrawalHistoryRecord] = []
    @Published var performanceData: [AgentPerformanceModel] = []
    @Published var performanceDataCount: Int = 0
    @Published var firstCommission: String = "0.0"
    @Published var secondCommission: String = "0.0"
    @Published var thirdCommission: String = "0.0"
    @Published var elegibleAmount: String = (UserDataManager.shared.getUserMoney()?.shareProfit ?? "0.00")
    @Published var inviteCodeApiLoading: Bool = false
    @Published var introductionApiLoading: Bool = false
    @Published var reportApiLoading: Bool = false
    @Published var performanceApiLoading: Bool = false
    @Published var isFetched: Bool = false
    
    @Published var startTime: String = Date().startOfDay().formattedDateString()
    @Published var endTime: String = Date().endOfDay().formattedDateString()
    
    func requestGetMoneys() {
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.getMoney) { (data: ApiResponseDataModel<AgentMoneyDataModel>) in
            if let response = data.datas {
                self.moneyDataModel = response
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
        }
    }
    
    func getAgentCenterData() {
        isLoading = true
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.getAgentCenter) { (data: ApiResponseDataModel<AgentCenterModel>) in
            if data.code == 0 {
                if let response = data.datas {
                    self.agentCenterModel = response
                    self.isLoading = false
                }
            } else {
                self.isLoading = false
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            self.isLoading = false
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
        }
    }
    
    func requestAgencyCenterWithCommissionData() {
        isLoading = true
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.getCommission) { (data: ApiResponseDataModel<AgentCommissionDataModel>) in
            if data.code == 0 {
                if let response = data.datas {
                    self.commissionDataModel = response
                    self.isLoading = false
                }
            } else {
                self.isLoading = false
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            self.isLoading = false
            debugPrint("failure", err)
        }
    }
    
    func requestAgencyCenterWithShareProfitData() {
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.receiveShareProfit) { (data: ApiResponseDataModel<String>) in
            Toast.showPositiveMessage(message: data.message)
            self.requestGetMoneys()
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
        }
    }
    
    func elegibleWithdrawAmount() {
        if let money = UserDataManager.shared.getUserMoney()?.shareProfit {
            CustomLoader.show(autoHide: true)
            RestApi.fetchData(urlRequest: AgentCenterApiRouter.eligibleWithdraw(amount: money)) { (data: ApiResponseDataModel<String>) in
                if data.code == 0 {
                    let model = UserMoneyData(
                        money: UserDataManager.shared.getUserMoney()?.money,
                        drawMoney: UserDataManager.shared.getUserMoney()?.drawMoney,
                        unfinshTurnover: UserDataManager.shared.getUserMoney()?.unfinshTurnover,
                        washCode: UserDataManager.shared.getUserMoney()?.washCode,
                        shareProfit: "0.00"
                    )
                    UserDataManager.shared.setUserMoney(userMoney: model)
                    self.elegibleAmount = UserDataManager.shared.getUserMoney()?.shareProfit ?? "0.00"
                    CustomLoader.hide()
                    Toast.showPositiveMessage(message: mobileReceivedSuccessfully.localizable)
                } else {
                    CustomLoader.hide()
                    AlertMessage.shared.showAlert(message: data.message)
                }
            } failure: { err in
                // ToDo: need to handle the error messages here
                CustomLoader.hide()
                debugPrint("failure", err)
            }
        }
    }
    
    func getEveryoneSpreadData() {
        inviteCodeApiLoading = true
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.getInviteCode) { (data: ApiResponseDataModel<InviteCodeModel>) in
            if data.code == 0 {
                if let linkData = data.datas {
                    self.inviteCodeModel = linkData
                    self.inviteCodeApiLoading = false
                }
            } else {
                self.inviteCodeApiLoading = false
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            self.inviteCodeApiLoading = false
            debugPrint("failure", err)
        }
    }
    
    func getPeopleProportionData() {
        introductionApiLoading = true
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.getAgentIntroduction) { (data: ApiResponseDataModel<AgentIntroductionDataModel>) in
            if data.code == 0 {
                if let response = data.datas {
                    self.introductionData = response
                    self.firstCommission = self.introductionData?.agentRebateLevel1 ?? "0.0"
                    self.secondCommission = self.introductionData?.agentRebateLevel2 ?? "0.0"
                    self.thirdCommission = self.introductionData?.agentRebateLevel3 ?? "0.0"
                    self.introductionApiLoading = false
                }
            } else {
                self.introductionData = nil
                self.introductionApiLoading = false
                AlertMessage.shared.showAlert(message: data.message)
                
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            self.introductionApiLoading = false
            debugPrint("failure", err)
        }
    }
    
    func getProxyReport() {
        reportApiLoading = true
        RestApi.fetchData(urlRequest: AgentCenterApiRouter.getProxyReport) { (data: ApiResponseDataModel<AgentReportDataModel>) in
            CustomLoader.hide()
            if data.code == 0 {
                if let response = data.datas {
                    self.reportData = response
                    self.reportApiLoading = false
                } else  {
                    self.reportApiLoading = false
                    self.reportData = nil 
                }
            } else {
                self.reportApiLoading = false
                self.reportData = nil
                AlertMessage.shared.showAlert(message: data.message)
            }
        } failure: { err in
            self.reportApiLoading = false
            debugPrint("failure", err)
            CustomLoader.hide()
        }
    }
    
    func getPerformanceData(pageNum: Int, completion: @escaping () -> Void) {
        let dict: [String: Any] = [
            "pageNum": pageNum,
            "pageSize": Constants.pageSize,
            "memberAccount": searchValue,
            "startTime": startTime,
            "endTime": endTime,
            "currency": UserPreference.shared.getUserCurrencyCode()
        ]
        RestApi.fetchData(
            urlRequest: AgentCenterApiRouter.getPerformance(dict: dict)
        ) { (res: ApiResponseDataModel<DataListing<[AgentPerformanceModel]>>) in
            if let datas = res.datas, res.code == 0 {
                self.performanceDataCount = datas.count ?? 0
                if let data = datas.data {
                    self.performanceData.append(contentsOf: data)
                }
                completion()
            } else {
                self.performanceData = []
                completion()
            }
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
            self.performanceData = []
            completion()
        }
    }
    
    //    func shortData(shortType: AgentShortType, isAscending: Bool) {
    //        let sortedUsers = performanceData.sorted { obj1, obj2 in
    //            switch shortType {
    //            case .turnover:
    //                return isAscending ? obj1.directBetAmount > obj2.directBetAmount : obj1.directBetAmount < obj2.directBetAmount
    //            case .directContribution:
    //                return isAscending ? obj1.directProfitAmount > obj2.directProfitAmount : obj1.directProfitAmount < obj2.directProfitAmount
    //            case .totalContribution:
    //                return isAscending ? obj1.otherProfitAmount > obj2.otherProfitAmount : obj1.otherProfitAmount < obj2.otherProfitAmount
    //            }
    //        }
    //        performanceData = sortedUsers
    //    }
  
}
