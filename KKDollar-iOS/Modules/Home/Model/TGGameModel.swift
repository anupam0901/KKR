//
//  TGGameModel.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 23/10/24.
//

import Foundation
import Combine

// MARK: - GameListModel
struct TGGameData: Codable {
    let limitPlanVoList: [LimitPlanVoList]?

    enum CodingKeys: String, CodingKey {
        case limitPlanVoList
    }
}

// MARK: - LimitPlanVoList
struct LimitPlanVoList: Codable {
    let createdBy, updatedBy, createdTime, updatedTime: String?
    let languageCode, name: String?
    let limitID, status, sort: Int?
    let detailVoList: [DetailVoList]?

    enum CodingKeys: String, CodingKey {
        case createdBy, updatedBy, createdTime, updatedTime, languageCode, name
        case limitID = "limitId"
        case status, sort, detailVoList
    }
}
// MARK: - DetailVoList
struct DetailVoList: Codable {
    let limitID, gameID: Int?
    let gameName: String?
    let playID: String?
    let playName: String?
    let max, min: Int?
    let odds, odds1, odds2: Double?

    enum CodingKeys: String, CodingKey {
        case limitID = "limitId"
        case gameID = "gameId"
        case gameName
        case playID = "playId"
        case playName, max, min
        case odds, odds1, odds2
    }
}
