//
//  LuckyWheelViewModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/24.
//

import Foundation
import SwiftUI

class LuckyWheelViewModel: ObservableObject {    
    // MARK: Lucky Spinning
    @Published var anonymousAwardList: [AnonymousAwardModel]?
    @Published var isanonymousAwardListFetched: Bool = false
    @Published var userAwardList: [AnonymousAwardModel] = []
    @Published var userAwardListCount: Int = 0
    @Published var isuserAwardListFetch: Bool = false
    @Published var turntableAward: [AnonymousAwardModel]?
    @Published var turntableNum: TurntableFreeSpinCount?
    @Published var successSpin: AnonymousAwardModel?
    @Published var newSuccessSpin: AnonymousAwardModel?
    
    func getAnonymousAwardList(activityId: Int, completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: LuckyWheelRouter.getAnonymousAwardList(activityId: activityId)) { (res: ApiResponseDataModel<[AnonymousAwardModel]>) in
            if let datas = res.datas {
                self.anonymousAwardList = datas
            } else {
                self.anonymousAwardList = []
            }
            completion()
        } failure: { err in
            debugPrint("failure \(err)")
            self.anonymousAwardList = []
            completion()
        }
    }
    
    func getUserAwardList(activityId: Int, pageNum: Int, completion: @escaping () -> Void) {
        let dict = [
            "activityId": activityId,
            "pageNum": pageNum,
            "pageSize": Constants.pageSize,
            "type": 2
        ]
        RestApi.fetchData(urlRequest: LuckyWheelRouter.getUserAwardList(dict: dict)) { (res: ApiResponseDataModel<DataListing<[AnonymousAwardModel]>>) in
            if let datas = res.datas {
                self.userAwardListCount = datas.count ?? 0
                if let data = datas.data {
                    self.userAwardList.append(contentsOf: data)
                }
            }
            completion()
        } failure: { err in
            debugPrint("failure \(err)")
            completion()
        }
    }
    
    func getTurntableAward(activityId: Int, completion: @escaping (Bool) -> Void) {
        let dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: LuckyWheelRouter.getfindTurntableAward(dict: dict)) { (res: ApiResponseDataModel<[AnonymousAwardModel]>) in
            if let datas = res.datas {
                self.turntableAward = datas
            }
            completion(true)
        } failure: { err in
            debugPrint("failure \(err)")
            completion(false)
        }
    }
    
    func getTurntableNum(activityId: Int, completion: @escaping () -> Void) {
        let dict = [
            "activityId": activityId
        ]
        RestApi.fetchData(urlRequest: LuckyWheelRouter.getfindTurntableNum(dict: dict)) { (res: ApiResponseDataModel<TurntableFreeSpinCount>) in
            if let datas = res.datas {
                self.turntableNum = datas
            }
            completion()
        } failure: { err in
            debugPrint("failure \(err)")
            completion()
        }
    }
    
    func onTapTurntableLottery(activityId: Int, lotteryType: Int, completion: @escaping (TurntableLottery?) -> Void) {
        let dict = [
            "activityId": activityId,
            "lotteryType": lotteryType // Type: 1-Free Spin, 2-Super Spin
        ]
        RestApi.fetchData(urlRequest: LuckyWheelRouter.tapTurntableLottery(dict: dict)) { (res: ApiResponseDataModel<TurntableLottery>) in
            if let datas = res.datas, res.code == 0 {
                self.successSpin = AnonymousAwardModel(recordID: datas.recordID, awardType: datas.type, awardAmount: datas.award, multiplier: datas.multiply)
                completion(datas)
            } else {
                completion(nil)
                AlertMessage.shared.showAlert(message: res.message)
            }
        } failure: { err in
            debugPrint("failure \(err)")
            completion(nil)
        }
    }  
    
    func onReceiveTurnTable(activityId: Int, recordId: Int, completion: @escaping (Bool) -> Void) {
        let dict: [String: Any] = [
            "activityId": activityId,
            "recordId": [recordId]
        ]
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: LuckyWheelRouter.receiveTurnTable(dict: dict)) { (res: ApiResponseDataModel<String?>) in
            if res.code == 0 {
                Toast.showPositiveMessage(message: mobileClaimedSuccessfully.localizable)
                completion(true)
                CustomLoader.hide()
            } else {
                AlertMessage.shared.showAlert(message: res.message)
                completion(false)
                CustomLoader.hide()
            }
        } failure: { err in
            debugPrint("failure \(err)")
            completion(false)
            CustomLoader.hide()
        }
    }
    
    func amountTypeFormat(type: Int, amount: Double) -> String {
        if type == 1 {
            return Utilize.formatToCurrency(amount, withFractionZero: false)
        } else if type == 2 {
            return "VIP\(Int(amount))"
        } else {
            return "\(amount)"
        }
    }
}
