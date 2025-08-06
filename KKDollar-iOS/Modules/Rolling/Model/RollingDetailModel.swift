//
//  RollingDetailModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/9/23.
//

import Foundation

struct RollingDetailModel: Codable {
    let gameID, gameName, dateTime: String?
    let validbet: String?
    let rate: String?
    let amount: Double?

    enum CodingKeys: String, CodingKey {
        case gameID = "gameId"
        case gameName, validbet, rate, amount, dateTime
    }
}
