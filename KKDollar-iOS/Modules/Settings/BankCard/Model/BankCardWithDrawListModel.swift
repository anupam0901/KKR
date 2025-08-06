//
//  BankCardListModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 15/9/23.
//

import Foundation

// MARK: - UserBankCardModel
struct UserBankCardModel: Codable, Hashable {
    let id, bankID: Int?
    let bankAccount, bankName, bankLogo, realName, paymentCode, address: String?
    let defaultCard: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case bankID = "bankId"
        case bankAccount, bankName, bankLogo, realName, defaultCard, paymentCode, address
    }
}

// MARK: - UserVirtualCoinModel
struct UserVirtualCoinModel: Codable, Hashable {
    var coinName: String?
    var virtualCoinIcon: String?
    var id, virtualCoinID, protocolsID: Int?
    var virtualCoinAddress: String?
    var isEnabled: Int?
    var bindingTime: String?
    var protocols: String?
    var holderName: String?
    var bindStatus, merchantID, memberID: Int?

    enum CodingKeys: String, CodingKey {
        case coinName, virtualCoinIcon, id
        case virtualCoinID = "virtualCoinId"
        case protocolsID = "protocolsId"
        case virtualCoinAddress, isEnabled, bindingTime, bindStatus, protocols, holderName
        case merchantID = "merchantId"
        case memberID = "memberId"
    }
}

// MARK: - VirtualCoinlistModel
struct VirtualCoinlistModel: Codable, Hashable {
    var id: Int?
    var coinName: String?
    var virtualCoinIcon: String?
    var coinProtocolsList: [CoinProtocolsList]?
}

// MARK: - CoinProtocolsList
struct CoinProtocolsList: Codable, Hashable {
    var id: Int?
    var protocols: String?
    var virtualCoinID: Int?

    enum CodingKeys: String, CodingKey {
        case id, protocols
        case virtualCoinID = "virtualCoinId"
    }
}
