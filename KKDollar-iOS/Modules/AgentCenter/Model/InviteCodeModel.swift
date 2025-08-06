//
//  InviteCodeModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 06/09/24.
//

import Foundation
struct InviteCodeModel: Codable {
    let id: String?
    let agentId: Int?
    let parentMemberId: Int?
    let merchantId: Int?
    let inviteLink: String?
    let type: Int?
    let code: String?
    let recommender: String?

    enum CodingKeys: String, CodingKey {

        case id
        case agentId
        case parentMemberId
        case merchantId
        case inviteLink
        case type
        case code
        case recommender
    }
}
