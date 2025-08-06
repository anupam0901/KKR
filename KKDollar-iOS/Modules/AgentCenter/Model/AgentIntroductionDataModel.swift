//
//  AgentIntroductionDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 25/09/23.
//

import Foundation

struct AgentIntroductionDataModel: Codable {
    let agentRebateLevel1: String?
    let agentRebateLevel2: String?
    let agentRebateLevel3: String?

    enum CodingKeys: String, CodingKey {

        case agentRebateLevel1
        case agentRebateLevel2
        case agentRebateLevel3
    }
}
