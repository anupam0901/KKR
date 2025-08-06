//
//  ActivityJoinInfoModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 18/09/24.
//

import Foundation

struct ActivityJoinInfoModel: Codable {
    let joinFlag: Bool
    let level, status, rank: Int?
    let awardAmount, turnovers: Double?
    let multiplier: Double?
}

struct RunningWaterModel: Codable {
    let effectBet: Double?
    let claimedLevel: [Int]?

    enum CodingKeys: String, CodingKey {
        case effectBet
        case claimedLevel
    }
}
