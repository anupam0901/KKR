//
//  WithdrawalHistoryModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//

import Foundation

struct WithdrawalHistoryModel: Codable {
    let id: UUID = UUID()
    let orderStatus: String?
    let createdTime: String?
    let amount: Double?
    let method: String?
    let bankAccount: String?
    let remark: String?

    enum CodingKeys: String, CodingKey {
        case orderStatus
        case createdTime
        case amount
        case method
        case bankAccount
        case remark
    }
}
