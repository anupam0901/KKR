//
//  NewMemberFDJoinInfoModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 22/04/25.
//

import Foundation
struct NewMemberFDJoinInfoModel: Codable {
    let rechargeFlag: Bool?
    let winStatus: Int?
    let claimedAmount: Int?
    let pendingAmount: Int?
    let cumulativeCoding: Int?
    let completedCoding: Int?
    let winAmount: Int?
    let rechargeTimes: Int?

    enum CodingKeys: String, CodingKey {

        case rechargeFlag
        case winStatus
        case claimedAmount
        case pendingAmount
        case cumulativeCoding
        case completedCoding
        case winAmount
        case rechargeTimes
    }
}
