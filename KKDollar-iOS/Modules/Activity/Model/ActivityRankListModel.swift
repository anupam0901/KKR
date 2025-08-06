//
//  ActivityRankListModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 25/09/24.
//

import Foundation

struct ActivityRankListModel: Codable {
    let count: Int
    let code: Int
    let data: [ActivityList]
}

struct ActivityList: Codable {
    let memberName: String?
    let memberId: Int?
    let memberAccount: String?
    let runningWater: Double?
    let rankNo: Int?
}
