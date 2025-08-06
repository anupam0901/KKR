//
//  LuckyWheelModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/24.
//

import Foundation

struct TurntableLottery: Codable {
    var recordID, type, turnover: Int?
    var multiply: Double?
    var award: Double?
    var awardDetail: AwardDetail?

    enum CodingKeys: String, CodingKey {
        case recordID = "recordId"
        case type, award, turnover, multiply, awardDetail
    }
}

// MARK: - AwardDetail
struct AwardDetail: Codable {
    var awardType: Int?
    var image: String?
    var amount: Double?
    var freeWinRatio, superWinRatio: Int?
}

struct TurntableFreeSpinCount: Codable {
    var lotteryCnt: Int? = 0
    var bindCard: Bool? = false
    var rechargeCnt: Int? = 0
}
