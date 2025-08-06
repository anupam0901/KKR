//
//  RegisterBonusActivityCustomerInfoModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 13/09/24.
//

import Foundation

struct RegisterBonusActivityCustomerInfoModel: Codable {
    let cumulativeEffectiveFlow: Double?
    let maxSingleRecharge: Double?
    let dayIndex: Int?
    let participationFlag: Bool?
    let daysReceived: [Int]?

    enum CodingKeys: String, CodingKey {
        case cumulativeEffectiveFlow
        case maxSingleRecharge
        case dayIndex
        case daysReceived
        case participationFlag
    }
}
