//
//  RechargeJoinInfoModel.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 4/3/25.
//

import SwiftUI

// MARK: - RechargeJoinInfoModel
struct RechargeJoinInfoModel: Codable {
    let todayJoinTimes: Int?
    let rechargeMoney, awardAmount: Double?
}

struct RechargeActivityRange {
    let id: Int
    let minAmount, maxAmount: Double
}

struct DailyRechargeActivityAmountModel {
    let id: Int
    let minAmount: Double
}
