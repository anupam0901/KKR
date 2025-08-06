//
//  BankCardListModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 16/9/23.
//

import Foundation

// MARK: - BankCard
struct BankCard: Codable {
    let id: Int?
    let bankName, bankCode, bankIcon: String?
}

struct SubmitBankCardModel {
    var bankId, bankType: Int
    var bankName, bankAccount, address, realName, paymentCode: String
}

struct SuccessSubmitBankCard: Codable {
    let memberID, bankID, merchantID: Int?
    let memberAccount, bankName, cardholdersName, bankCardNumber: String?
    let bankType, agentID: Int?

    enum CodingKeys: String, CodingKey {
        case memberID = "memberId"
        case bankID = "bankId"
        case merchantID = "merchantId"
        case memberAccount, bankName, cardholdersName, bankCardNumber, bankType
        case agentID = "agentId"
    }
}
