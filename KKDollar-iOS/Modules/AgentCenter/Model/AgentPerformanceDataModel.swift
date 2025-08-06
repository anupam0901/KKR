//
//  AgentPerformanceDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 27/09/23.
//

import Foundation

struct AgentPerformanceModel: Codable {
    let userId: Int?
    let account: String?
    let directBetAmount: String?
    let directProfitAmount: String?
    let otherProfitAmount: String?
    let rechargeAmount: String?

    enum CodingKeys: String, CodingKey {
        case userId
        case account
        case directBetAmount
        case directProfitAmount
        case otherProfitAmount
        case rechargeAmount
    }
}
