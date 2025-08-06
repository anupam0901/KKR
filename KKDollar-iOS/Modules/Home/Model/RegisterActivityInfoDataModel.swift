//
//  RegisterActivityInfoDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 29/08/23.
//

import Foundation

// MARK: - RegisterActivityInfoDataModel
struct RegisterActivityInfoDataModel: Codable {
    let rewardInfoDays: [String: String]?
    let todayReceiveStatus: Int?
    let platformActivityRecordList: String?
    let sysDate, userReceiveNum, recharge, userStatus: Int?
    let userCreateTime: Int?
    let endTime: String?
    let flow: Int?
    let rechargeActivityConfigVo: RechargeActivityConfigVo?
    let startTime: String?
    let status, userReachDate: Int?
}

// MARK: - RechargeActivityConfigVo
struct RechargeActivityConfigVo: Codable {
    let todayFlow: Int?
    let singleRecharge: Int?
    let rechargeToday: Int?
}
