//
//  AgentMyTeamDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 19/09/23.
//

import Foundation

// MARK: - AgentMyTeamDataModel
struct AgentCenterModel: Codable {
    let userId: String?
    let rechargeAmount: String?
    let betAmount: String?
    let commission: String?
    let yesterdayCommission: String?
    let thisWeekCommission: String?
    let newNum: Int?
    let allGroupNum: Int?
    let directGroupNum: Int?
    let activePlayersToday: Int?
    let yesterdayProfitAmount: String?

    enum CodingKeys: String, CodingKey {
        case userId
        case rechargeAmount
        case betAmount
        case commission
        case yesterdayCommission
        case thisWeekCommission
        case newNum
        case allGroupNum
        case directGroupNum
        case activePlayersToday
        case yesterdayProfitAmount
    }
}
