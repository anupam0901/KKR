//
//  PrizeClaimModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 25/09/24.
//

import Foundation

struct PrizeClaimData: Codable {
    let activityId: Int?
    let activityType: Int?
    let activityName: String?
    let details: [PrizeClaimDetails]?
    var expanded: Bool = false
    enum CodingKeys: String, CodingKey {

        case activityId
        case activityType
        case activityName
        case details
    }
}

struct PrizeClaimDetails: Codable {
    let recordId: Int?
    let awardType: Int?
    let level: Int?
    let timeLine: String?
    let awardAmount: Double?
    let gameVenueCode: String?
    let dayIndex: Int?
    let rechargeAmount: Double?

    enum CodingKeys: String, CodingKey {

        case recordId
        case awardType
        case level
        case timeLine
        case awardAmount
        case gameVenueCode
        case dayIndex
        case rechargeAmount
    }
}
