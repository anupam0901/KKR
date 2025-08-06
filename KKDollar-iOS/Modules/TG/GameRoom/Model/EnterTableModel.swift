//
//  EnterTableModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 05/07/25.
//

import Foundation

struct TableGroupRes: Codable {
    let datas: TableGroupData?
    let respCode: Int
    let respMsg: String

    enum CodingKeys: String, CodingKey {
        case datas
        case respCode = "code"
        case respMsg = "message"
    }
}

struct TableGroupData: Codable {
    let groupID: Int?
    let groupNo, seatNo: String?
    let groupUsers: [String: GroupUser]?

    enum CodingKeys: String, CodingKey {
        case groupID = "groupId"
        case groupNo, seatNo, groupUsers
    }
}

struct GroupUser: Codable {
    let userID: Int
    let seatNo, symbol, nickname, username: String?
    let groupID: Int?
    let money: Double?
    let currency: String?

    enum CodingKeys: String, CodingKey {
        case userID = "userId"
        case seatNo, symbol, nickname, username
        case groupID = "groupId"
        case money, currency
    }
}

struct UserMoneyResponse: Codable {
    let code: Int
    let datas: CurrencyDatas?
    let message: String
}

struct CurrencyDatas: Codable {
    let balance: Double?
    let symbol: String?
}
