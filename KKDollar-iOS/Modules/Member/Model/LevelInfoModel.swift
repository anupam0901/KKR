//
//  LevelInfoModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 14/9/23.
//

import Foundation

// MARK: - LevelInfoModel
struct LevelInfoModel: Codable {
    let level, nextLevel: Int?
    let currentWater, riseWater, riseNeedWater, keepNeedBet: String
    let showKeepFlag, todayAwardFlag, riseAwardFlag: Bool
    let todayAward, riseAward: String
    let riseDeposit, riseNeedDeposit, currentDeposit: String?
    var vipConfiguration: VipConfiguration?
}

// MARK: - VipConfiguration
struct VipConfiguration: Codable {
    var configurations: [LevelModel]?
    let descriptions: String?
}

// MARK: - Configuration
struct LevelModel: Codable {
    let vipLevel: Int?
    let vipLevelName: String
    let turnoverPromotion, depositsPromotion, flowRelegation, dailyRewards, promotionRewards: Double
    let dailyRewardsVisibility, promotionRewardsVisibility, turnoverPromotionVisibility: Int
    let depositsPromotionVisibility, flowRelegationVisibility: Int
    var claimingPromotionRewards: Bool?
    var hasRiseFlag: Int?
}

struct Rule: Codable {
    let zh, en, km, ms, th: String?
}
