//
//  UserInfoDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 19/08/23.
//

import Foundation

// MARK: - User Info Data Model
struct UserInfoDataModel: Codable {
    var userID: Int?
    var name, account, headImg, realName: String?
    var email, qq, webChat, phone: String?
    var phoneAreaCode, inviteCode, domain, superiorAccount: String?
    var recommender: String?
    var level: Int?
    var hasAward: Bool?
    var passwordStatus: Int?
    var bindCardNumber: Int?
    var chips: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case name, account, headImg, realName, email, qq, webChat, phone, phoneAreaCode, chips
        case inviteCode, domain, superiorAccount, recommender, level, hasAward, passwordStatus, bindCardNumber
    }
}
