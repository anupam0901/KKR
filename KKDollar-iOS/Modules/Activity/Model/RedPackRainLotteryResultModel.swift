//
//  RedPackRainLotteryResultModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 21/09/24.
//

import Foundation
struct RedPackRainLotteryResultModel: Codable {
    let winPrize: Bool?
    let count: Int?
    let totalAward: Double?
    let withdrawAward: Double?
    let nextTimes: String?

    enum CodingKeys: String, CodingKey {

        case winPrize
        case count
        case totalAward
        case withdrawAward
        case nextTimes
    }
}

struct RedPackRainClickModel: Codable {
    let award: Double?
    let winPriceNumber: Int?

    enum CodingKeys: String, CodingKey {
        case award
        case winPriceNumber
    }
}

struct RedPackRemainCountModel: Codable {
    let winPriceTimes: Int?
    let remainingTimes: Int?

    enum CodingKeys: String, CodingKey {
        case winPriceTimes
        case remainingTimes
    }
}
